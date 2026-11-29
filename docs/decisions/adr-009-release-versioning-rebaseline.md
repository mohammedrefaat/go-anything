# ADR-009: Release Versioning Re-baseline from v2.x to v1.x

* **Status:** Resolved
* **Date:** 2026-11-29
* **Deciders:** Mohammed Refaat / go-anything core team

---

## 1. Context & Problem Statement

The `go-anything` Go module path is `github.com/mohammedrefaat/go-anything` (without a `/v2` major-version suffix). Previously, product releases were tagged as `v2.0.0` and `v2.0.1`.

Under Go's semantic import versioning rules, any `v2+` tag on a module without a `/v2` path suffix is rejected by the Go toolchain and module proxy for `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` and `go get` resolution.

Because the project has essentially zero external consumers at this stage, a clean re-baseline of the product release numbering is viable.

---

## 2. Decision

1. **Keep the module path as-is:** `github.com/mohammedrefaat/go-anything` (do **not** add `/v2`).
2. **Renumber the product release series to `v1.x`:**
   - `v2.0.0` is dropped and folded into `v1.1.0`.
   - `v2.0.1` becomes `v1.1.0` (current release target).
   - `v2.1.0` (planned security advisory/audit) becomes `v1.2.0`.
   - `v2.2.0` (planned security parity/enforcement) becomes `v1.3.0`.
   - `v1.0.0` is **never reused** (it already exists as the M7 release, and the Go module proxy treats published versions as immutable).
3. **Withdraw `v2.0.0` / `v2.0.1` tags & releases:** Delete the `v2.0.0` and `v2.0.1` git tags and GitHub Releases, and deprecate `2.0.1` on npm if published.
4. **Decouple internal contract versions:** Evidence `profile_version` (`"2.0.1"`) and `schema_version` (`"v2"`, `schemas/v2/`) are independent of the product release version and remain unchanged (ADR-008).

---

## 3. Alternatives Considered

### Alternative A: Bump module path to `github.com/mohammedrefaat/go-anything/v2`
- **Rejected:** Requires rewriting every internal Go import path across the repository and breaking all `pkg/adapterkit` consumers, for zero practical benefit given the current user base.

### Alternative B: Keep `v2.0.1` and tell users to clone & build from source
- **Rejected:** Breaks standard `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` onboarding.

---

## 4. Consequences

### Positive
- `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` resolves `v1.1.0` cleanly via the Go module proxy.
- No breaking import path churn for `pkg/adapterkit` or internal packages.

### Negative / Neutral
- Historical `v2.0.0` / `v2.0.1` entries remain documented in `CHANGELOG.md` and this ADR for auditability.
- A regression test (`cmd/go-anything/version_guard_test.go`) guards against accidental reintroduction of `v2.x` product-version strings outside the explicit allowlist.
