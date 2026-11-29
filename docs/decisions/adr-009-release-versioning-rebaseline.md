# ADR-009: Release Versioning Strategy (`v1.x` Series)

* **Status:** Resolved
* **Date:** 2026-11-29
* **Deciders:** Mohammed Refaat / go-anything core team

---

## 1. Context & Problem Statement

The `go-anything` Go module path is `github.com/mohammedrefaat/go-anything` (without a `/v2` major-version suffix).

Under Go's semantic import versioning rules, any `v2+` tag on a module without a `/v2` path suffix is rejected by the Go toolchain and module proxy for `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` and `go get` resolution.

---

## 2. Decision

1. **Keep the module path as-is:** `github.com/mohammedrefaat/go-anything` (do **not** add `/v2`).
2. **Use the `v1.x` product release series:**
   - `v1.1.0` — current release target (hot-path sidecars, JS adapter, gate & security hardening).
   - `v1.2.0` — planned security advisory/audit release.
   - `v1.3.0` — planned security parity/enforcement release.
   - `v1.0.0` is **never reused** (it already exists as the M7 release, and the Go module proxy treats published versions as immutable).
3. **Decouple internal contract versions:** Evidence `profile_version` (`"2.0.1"`) and `schema_version` (`"v2"`, `schemas/v2/`) are independent of the product release version and remain unchanged (ADR-008).

---

## 3. Alternatives Considered

### Alternative A: Bump module path to `github.com/mohammedrefaat/go-anything/v2`
- **Rejected:** Requires rewriting every internal Go import path across the repository and breaking all `pkg/adapterkit` consumers.

---

## 4. Consequences

### Positive
- `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` resolves `v1.1.0` cleanly via the Go module proxy.
- No breaking import path churn for `pkg/adapterkit` or internal packages.

### Negative / Neutral
- A regression test (`cmd/go-anything/version_guard_test.go`) guards against accidental introduction of `v2.x` product-version strings.
