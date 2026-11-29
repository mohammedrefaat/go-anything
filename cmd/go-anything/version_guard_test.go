package main

import (
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestNoV2ProductVersions verifies that no tracked documentation, packaging manifest,
// or status generator contains a product-version string matching ^v?2\.\d+\.\d+
// outside an explicit allowlist (profile_version, schemas/v2, external specs, and
// ADR-009/CHANGELOG historical notes).
func TestNoV2ProductVersions(t *testing.T) {
	root, err := filepath.Abs("../..")
	require.NoError(t, err)

	v2VersionRe := regexp.MustCompile(`\bv?2\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?\b`)

	isAllowListedFile := func(relPath string) bool {
		norm := strings.TrimPrefix(filepath.ToSlash(filepath.Clean(relPath)), "./")
		switch strings.ToLower(norm) {
		case "changelog.md",
			"decisions.md",
			"docs/decisions/adr-008-gate-profile-staging.md",
			"docs/decisions/adr-009-release-versioning-rebaseline.md":
			return true
		default:
			return false
		}
	}

	isAllowListedLine := func(line string) bool {
		return strings.Contains(line, "profile_version") ||
			strings.Contains(line, "FullProfileVersionV201") ||
			strings.Contains(line, "semver.org/spec/v2.0.0") ||
			strings.Contains(line, "Semantic Versioning 2.0.0") ||
			strings.Contains(line, "SARIF 2.1.0")
	}

	isTargetExt := func(name string) bool {
		switch strings.ToLower(filepath.Ext(name)) {
		case ".md", ".html", ".yaml", ".yml", ".json", ".js":
			return true
		default:
			return false
		}
	}

	tests := []struct {
		name string
		run  func(t *testing.T)
	}{
		{
			name: "Allow-list matches exact repository-relative paths only",
			run: func(t *testing.T) {
				assert.True(t, isAllowListedFile("CHANGELOG.md"))
				assert.True(t, isAllowListedFile("DECISIONS.md"))
				assert.True(t, isAllowListedFile("docs/decisions/adr-008-gate-profile-staging.md"))
				assert.True(t, isAllowListedFile("docs/decisions/adr-009-release-versioning-rebaseline.md"))
				assert.False(t, isAllowListedFile("README.md"))
				assert.False(t, isAllowListedFile("packaging/npm/package.json"))
			},
		},
		{
			name: "Docs, manifests, and genstatus have zero v2.x product version strings",
			run: func(t *testing.T) {
				var violations []string

				err := filepath.Walk(root, func(path string, info os.FileInfo, err error) error {
					if err != nil {
						return err
					}

					rel, err := filepath.Rel(root, path)
					if err != nil {
						return err
					}
					relSlash := filepath.ToSlash(rel)

					if info.IsDir() {
						switch info.Name() {
						case ".git", ".go-anything", "node_modules", "vendor", "testdata", "schemas", "demo":
							return filepath.SkipDir
						}
						return nil
					}

					if strings.HasPrefix(info.Name(), "RELEASE_RUNBOOK_") {
						return nil
					}

					// Check docs/manifests plus tools/genstatus/main.go.
					if !isTargetExt(info.Name()) && relSlash != "tools/genstatus/main.go" {
						return nil
					}

					if isAllowListedFile(relSlash) {
						return nil
					}

					data, err := os.ReadFile(path)
					if err != nil {
						return err
					}

					lines := strings.Split(string(data), "\n")
					for idx, line := range lines {
						if isAllowListedLine(line) {
							continue
						}
						if match := v2VersionRe.FindString(line); match != "" {
							violations = append(violations, relSlash+":"+strings.TrimSpace(line)+" (matched "+match+", line "+itoa(idx+1)+")")
						}
					}

					return nil
				})

				require.NoError(t, err)
				assert.Empty(t, violations, "Found %d unexpected v2.x product version string(s):\n%s",
					len(violations), strings.Join(violations, "\n"))
			},
		},
		{
			name: "go.mod module path has no /v2 suffix",
			run: func(t *testing.T) {
				data, err := os.ReadFile(filepath.Join(root, "go.mod"))
				require.NoError(t, err)
				firstLine := strings.SplitN(string(data), "\n", 2)[0]
				assert.Equal(t, "module github.com/mohammedrefaat/go-anything", strings.TrimSpace(firstLine))
			},
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, tc.run)
	}
}

func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	var buf [20]byte
	i := len(buf)
	for n > 0 {
		i--
		buf[i] = byte('0' + n%10)
		n /= 10
	}
	return string(buf[i:])
}
