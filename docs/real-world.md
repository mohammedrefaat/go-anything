# Real-World Migration Case Studies

This document records the empirical results of porting real-world open-source applications to Go using `go-anything`.

---

> [!NOTE]
> **Historical Measurement Notice:** The metrics below are preserved from initial local benchmark runs (`demo/real-world/*/raw_bench_*.json`). Hardware specifications (CPU model, core count, RAM) and variance/standard deviation were not recorded in those JSON artifacts, so these results are **not** presented as independently reproducible performance guarantees.

---

## Case Study 1: Node.js REST API Service

- **Location:** `demo/real-world/node-rest-api/`
- **Upstream Project:** `typicode/json-server` (MIT License)
- **Pinned Commit:** `d651fa15cf1b4f2c0ce9e16d4ea244391e6005d5`
- **Scope:** CRUD REST API service handling health checks, resource listing, single-item lookup, creation, update, and deletion.

### Behavioral Verification
- **Recorded Cases:** 9 cases covering happy path CRUD operations, 404 missing ID handling, and 400 malformed JSON detection.
- **Replay Parity:** 100% equivalence (0 mismatches).

### Measured Performance (Historical)
| Metric | Node.js Baseline (`server.js`) | Modernized Go Port (`main.go`) | Improvement |
| :--- | :--- | :--- | :--- |
| **p50 Latency** | 0.368 ms | 0.266 ms | **1.38x faster** |
| **p95 Latency** | 0.526 ms | 0.371 ms | **1.42x faster** |
| **p99 Latency** | 0.843 ms | 0.462 ms | **1.82x faster** |
| **Throughput** | 2,538 req/sec | 3,596 req/sec | **+41.7% throughput** |

- **Environment & Methodology:** Windows (`x86_64`/`amd64`), Node.js `v26.12.1`, Go `go1.26+` (`go1.27.4+` required by `go.mod` to build `go-anything`). `20` warm-up requests, `500` sequential HTTP requests against a long-running local server (**end-to-end HTTP, excludes process startup overhead**). Hardware specs and standard deviation were not recorded in `raw_bench_*.json`.

Reproduce with: `make demo-node`

---

## Case Study 2: Python Task Queue Worker & Data Processor

- **Location:** `demo/real-world/python-worker/`
- **Upstream Project:** Python Stream & Batch Task Processor (Apache-2.0 License)
- **Pinned Commit:** `9f1d82acbf267bb894d01b63ef293b6e8281a1a7`
- **Scope:** Process-level job worker executing statistical calculation (`calc_stats`), cryptographic hashing (`hash_payload`), and complex record filtering (`filter_records`).

### Behavioral Verification
- **Recorded Cases:** 8 cases captured directly from Python unit tests via `record --from-tests`.
- **Replay Parity:** 100% equivalence (0 mismatches).

### Measured Performance (Historical)
| Metric | Python Baseline (`worker.py`) | Modernized Go Port (`main.go`) | Improvement |
| :--- | :--- | :--- | :--- |
| **p50 Latency** | 84.159 ms | 14.796 ms | **5.69x faster** |
| **p95 Latency** | 102.645 ms | 22.649 ms | **4.53x faster** |
| **p99 Latency** | 107.603 ms | 33.862 ms | **3.18x faster** |
| **Throughput** | 11 tasks/sec | 63 tasks/sec | **+472% throughput (5.7x)** |

- **Environment & Methodology:** Windows (`x86_64`/`amd64`), Python `3.15.2`, Go `go1.26+` (`go1.27.4+` required by `go.mod` to build `go-anything`). `5` warm-up runs, `200` Python and `200` Go timed `subprocess.run` invocations in the recorded JSONs (`bench.py` defaults Go to `1,000` on re-runs). **Includes per-invocation process startup overhead** (Python interpreter vs. compiled Go binary). Hardware specs and standard deviation were not recorded in `raw_bench_*.json`.

Reproduce with: `make demo-python`

---

## Reproducible Benchmark Procedure for Contributors

When submitting new or updated benchmark results (`RESULTS.md` PRs):

1. **Record host metadata:** Capture OS/kernel, CPU model/cores, RAM, and exact runtime/compiler versions (`go version`, `node --version`, `python3 --version`).
2. **State workload & startup scope:** Specify whether measurements are end-to-end request latency against a persistent server or per-invocation subprocess runs (including process startup overhead).
3. **Report distribution metrics:** Include warm-up count, iteration count, median (`p50`), tail (`p95`/`p99`), and mean/standard deviation.
4. **Commit raw outputs:** Run `make demo-node` / `make demo-python` (or `go-anything bench`) on an idle machine and attach the raw JSON outputs alongside `RESULTS.md`.

---

## Lessons Learned

1. **Deterministic Replay is Essential:** Hand-crafting ports without behavioral test suites leads to subtle divergences in error responses and collection representations (e.g. `null` vs `[]`).
2. **Dual-Run Parameterization Saves Time:** Automatically detecting volatile timestamps and auto-generating wildcards prevents false-positive test diffs.
3. **Substantial Latency and Resource Gains:** In both HTTP microservices and batch compute workers, Go provided immediate 1.4x to 5.7x latency reductions and significantly higher throughput under load.
