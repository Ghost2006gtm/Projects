# C++ Mini Search Engine — Complete Guide

A positional, exact-phrase search engine built in **C++17** with a zero-dependency **Python + HTML/CSS/JS** web frontend.

---

## 1. Project Structure

```text
cpp-mini-search-engine/
├── src/
│   └── main.cpp           # Indexing, exact-phrase search, TF ranking, CLI + --json mode
├── docs/                  # 7 test fixtures covering edge cases
│   ├── algorithms_long.md
│   ├── empty.txt
│   ├── graphs.md
│   ├── quantum_intro.md
│   ├── quick_ref.txt
│   ├── sorting.md
│   └── stl_notes.txt
├── frontend/
│   └── index.html         # Browser UI (search bar, sample chips, TF badges, doc preview)
├── server.py              # Local HTTP server bridging browser requests to ./search --json
└── search                 # Compiled binary (gitignored)
```

---

## 2. Build & Run

Run all commands from inside `cpp-mini-search-engine/` so relative `docs/...` paths resolve:

```bash
cd cpp-mini-search-engine
g++ -std=c++17 -Wall -Wextra src/main.cpp -o search
```

### Interactive CLI Mode
```bash
./search
```

### JSON CLI Mode
```bash
./search --json "merge sort"
```

### Web UI Mode
```bash
python3 server.py
# Open http://127.0.0.1:8080
```

---

## 3. Architecture & Data Flow

```mermaid
flowchart LR
    Docs["docs/ (7 files)"] -->|"ifstream + getline"| DocVec["vector<Document> docs"]
    DocVec -->|"isBlankingline + tokenizeline"| Index["invertedIndex[word][docId]"]
    Query["User Query"] -->|"tokenizeline + collapseConsecutiveDuplicates"| Search["searchPhrase()"]
    Index --> Search
    Search -->|"runQuery() + std::sort"| Ranked["Sorted SearchResult[]"]
    Ranked -->|"./search (CLI)"| Terminal["Terminal Output"]
    Ranked -->|"./search --json"| Server["server.py (/api/search)"]
    Server --> UI["frontend/index.html"]
```

---

## 4. Codebase Breakdown

### Core Data Structures ([src/main.cpp](./src/main.cpp))

- **`Occurrence`** (`wordPos`, `lineNum`): 0-based word position in the document and 0-based line number in `doc.lines`.
- **`Document`** (`filename`, `totalWords`, `lines`): Holds a file's relative path, count of real indexed words (excluding blank lines), and raw lines for snippet display.
- **`SearchResult`** (`docId`, `matchCount`, `matchedLines`, `tfscore`): Stores per-document match count, deduplicated line numbers, and Term Frequency score (`matchCount / totalWords`).
- **`invertedIndex`** (`unordered_map<string, unordered_map<int, vector<Occurrence>>>`): Maps `word -> docId -> list of {wordPos, lineNum}`.

### Key Functions

1. **`isBlankingline(const string& line)`**
   - Returns `true` if a line is empty (`""`) or contains only whitespace (such as the 3-space line `"   "` in `docs/sorting.md`).
   - Uses `static_cast<unsigned char>(c)` before `std::isspace` to prevent undefined behavior on negative signed `char` values.
   - During indexing, blank lines increment `wordPos` by `1` without incrementing `doc.totalWords`. That 1-slot gap prevents phrases from matching across paragraph boundaries.

2. **`tokenizeline(const string& line)`**
   - Scans character-by-character using `std::isalnum(uc)` and `std::tolower(uc)`.
   - Strips Markdown (`#`, `**`, `` ` ``) and punctuation (`!`, `-`, `:`, `.`, etc.) while keeping alphanumeric tokens lowercase.
   - Uses `std::move(current)` + `current.clear()` on word boundaries (avoiding empty tokens on separator lines like `--- *** ---`), plus a final flush after the `for` loop for lines that end on a letter or digit.

3. **`collapseConsecutiveDuplicates(vector<string>& tokens)`**
   - Uses the erase–unique pattern (`std::unique` + `tokens.erase`) to collapse **adjacent** duplicate query tokens (e.g., `["merge", "merge", "sort"]` → `["merge", "sort"]`) while keeping non-adjacent repeats intact (`["step", "by", "step"]`).

4. **`findWordAtPos(...)` & `searchPhrase(...)`**
   - Looks up `tokens[0]` via `.find()` (required for `const` maps and avoids inserting missing keys).
   - For every `startOcc` of `tokens[0]` in a document, checks whether `tokens[i]` exists at `startOcc.wordPos + i`.
   - `tempLines` records the line number of each matched word (capturing both lines when a phrase wraps across a single newline).
   - After checking all occurrences in a document, `std::sort` + `std::unique` + `erase` deduplicates `matchedLines` so a line with multiple matches prints once while `matchCount` keeps the true total.

5. **`runQuery(...)` & Ranking Comparator**
   - Computes `r.tfscore = static_cast<double>(r.matchCount) / docs[r.docId].totalWords` (guarded by `totalWords > 0` so `docs/empty.txt` never divides by zero).
   - Sorts `results` with `std::sort` using a `[&docs]` lambda:
     1. `tfscore` descending (higher keyword density first)
     2. `matchCount` descending (more raw matches as 1st tie-breaker)
     3. `filename` ascending (alphabetical A–Z as final tie-breaker)

6. **Web Wrapper ([server.py](./server.py) & [frontend/index.html](./frontend/index.html))**
   - `escapeJson` + `--json` mode in `main.cpp` emit structured JSON when invoked with `./search --json "<query>"`.
   - `server.py` uses Python's `ThreadingHTTPServer` and `subprocess.run([SEARCH_BIN, "--json", query], ...)` (argument list, no `shell=True`) to serve `/api/search` and `/api/doc` (with path-traversal validation restricted to `docs/`).
   - `frontend/index.html` renders results with `textContent` + `<mark>` nodes (XSS-safe highlighting), sample query chips, light/dark theme toggle, and a `<dialog>` full-document viewer.

---

## 5. Test Fixtures (`docs/`)

| File | Purpose | Key Ground Truth (`"merge sort"`) |
|---|---|---|
| `docs/sorting.md` | Markdown stripping, double match on one line, single-newline wrap, 3-space paragraph break, `merge-sort` hyphen | **6** matches (or 5 if hyphens aren't split); line 10→11→12 blocked |
| `docs/quick_ref.txt` | Short file (19 tokens) testing high TF density | **1** match (`tfScore ≈ 0.052632`, beats `algorithms_long.md`) |
| `docs/algorithms_long.md` | Longer file with distractors (`merge the sort`, `sort and merge`, blank-line split) | **2** matches (`tfScore ≈ 0.015504`), `sorting` ×2 ignored |
| `docs/graphs.md` | Contains `sort` & `topological\nsort`, never `merge` | **0** matches (verifies AND / missing-word exclusion) |
| `docs/stl_notes.txt` | `binary search` ×2, `step by step` ×1, `--- *** ---` empty-token line | **0** matches |
| `docs/quantum_intro.md` | `quantum gate` normal ×1 + blank-line split ×1; no `merge` or `sort` | **0** matches |
| `docs/empty.txt` | 0-byte file guarding against division by zero in TF scoring | **0** matches |

---

## 6. Challenges & Key Takeaways (What Came Up During Building)

1. **Git & Branch Discipline**
   - Separating project work onto `CPP_MINI_SEARCH_ENGINE_V1` instead of committing to `main`, configuring global `user.name`/`user.email`, and keeping `docs/empty.txt` at 0 bytes when an editor newline snuck in.
2. **C++ Syntax & Type Safety**
   - Remember `;` after `struct { ... };` declarations and explicit return types (`void`) on functions.
   - `std::vector::push_back` is a member method (`doc.lines.push_back(line)`), not a free function.
   - `std::ifstream` is the file stream object; `file` (`std::string`) is just the path, and reading a whole file requires `while (getline(in, line))`.
   - `static_cast<unsigned char>(c)` before `<cctype>` (`isspace`, `isalnum`, `tolower`) prevents **runtime undefined behavior** on signed `char` platforms (it still compiles without the cast, which makes it easy to miss).
   - After `std::move(current)`, a moved-from `std::string` is in a valid-but-unspecified state, so `current.clear()` is still required before reusing it.
   - On `const` maps, use `.find(...)` instead of `[]` (which mutates the map).
3. **Indexing vs. Display Semantics**
   - Blank lines increment `wordPos` (to block cross-paragraph phrases) but **not** `doc.totalWords` (so TF density reflects real words).
   - Multi-word or wrapped matches push multiple line numbers into `matchedLines`; `std::sort` + `std::unique` + `erase` cleans up display lines while keeping `matchCount` accurate.

---

## 7. Possible Future Upgrades

### Quick Wins
- **Auto-discover files:** Replace the hardcoded `files` vector with `std::filesystem::directory_iterator("docs")` so adding new notes requires no recompilation.
- **Faster positional lookup:** Since `docIt->second` is already sorted by `wordPos`, replace the linear scan in `findWordAtPos` with `std::lower_bound` ($O(\log n)$ instead of $O(n)$).
- **TF-IDF ranking:** Multiply TF by IDF ($\log(N / \text{df})$) so rare terms outweigh common words in multi-term queries.
- **Configurable hyphen handling:** Decide whether `merge-sort` should stay one token or split into two (`merge`, `sort`).

### Architecture & Features
- **Pure C++ HTTP server (`cpp-httplib`):** Embed the server directly in C++ so `docs/` is indexed once at startup instead of re-indexing on every HTTP request.
- **Boolean & proximity operators:** Support `AND`, `OR`, `-exclude`, and `"phrase"~N` (within $N$ words).
- **Persistent index on disk:** Serialize `invertedIndex` and `docs` metadata to a binary/JSON file so large corpora load instantly.
- **Automated unit tests:** Add a small test runner (Catch2/GoogleTest or a C++ `assert` suite) that verifies every ground-truth expectation in `docs/` on each build.
