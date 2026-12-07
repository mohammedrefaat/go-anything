package analyzers

import (
	"context"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"strings"

	"golang.org/x/tools/go/analysis"
)

// All returns all custom quality gate analyzers.
func All() []*analysis.Analyzer {
	return []*analysis.Analyzer{
		HandlerPanicAnalyzer,
		GoroutineContextAnalyzer,
	}
}

// Diagnostic represents an issue reported by a custom analyzer.
type Diagnostic struct {
	Analyzer string `json:"analyzer"`
	Pos      string `json:"pos"`
	Message  string `json:"message"`
}

// CheckPackage inspects Go files in dir using the provided analyzers and returns all diagnostics.
func CheckPackage(ctx context.Context, dir string, analyzers ...*analysis.Analyzer) ([]Diagnostic, error) {
	if len(analyzers) == 0 {
		analyzers = All()
	}

	fset := token.NewFileSet()
	entries, err := os.ReadDir(dir)
	if err != nil {
		return nil, fmt.Errorf("failed to read directory %s: %w", dir, err)
	}

	pkgs := make(map[string][]*ast.File)
	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".go") {
			continue
		}
		filePath := filepath.Join(dir, entry.Name())
		f, err := parser.ParseFile(fset, filePath, nil, parser.ParseComments)
		if err != nil {
			return nil, fmt.Errorf("failed to parse file %s: %w", filePath, err)
		}
		pkgs[f.Name.Name] = append(pkgs[f.Name.Name], f)
	}

	var diagnostics []Diagnostic

	for _, pkgFiles := range pkgs {
		// Build pass per analyzer
		for _, a := range analyzers {
			pass := &analysis.Pass{
				Analyzer: a,
				Fset:     fset,
				Files:    pkgFiles,
				Report: func(d analysis.Diagnostic) {
					posStr := fset.Position(d.Pos).String()
					if rel, err := filepath.Rel(dir, posStr); err == nil {
						posStr = rel
					}
					diagnostics = append(diagnostics, Diagnostic{
						Analyzer: a.Name,
						Pos:      posStr,
						Message:  d.Message,
					})
				},
			}

			if a.Run != nil {
				if _, err := a.Run(pass); err != nil {
					return nil, fmt.Errorf("analyzer %s failed on %s: %w", a.Name, dir, err)
				}
			}
		}
	}

	return diagnostics, nil
}
