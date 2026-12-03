## Summary

<!-- Briefly describe what this PR changes and why. -->

## Type of Change

- [ ] Bug fix
- [ ] New feature / adapter
- [ ] Documentation / Quickstart / packaging
- [ ] CI / security hardening

## Verification Checklist

- [ ] `gofmt -s -w .`
- [ ] `go vet ./...`
- [ ] `go test -race ./...` (or `go test ./...` if CGO is unavailable locally)
- [ ] `go run ./tools/genstatus --check` (if CLI commands or MCP tools changed)
- [ ] No `.go-anything/local/` files or secrets committed
