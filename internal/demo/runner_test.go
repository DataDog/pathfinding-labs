package demo

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// The demo and cleanup scripts call `terraform output` to read credentials, so
// they must resolve terraform to the plabs-managed binary that wrote the state.
func TestRunDemoPutsManagedBinDirFirstOnPath(t *testing.T) {
	scenarioDirectory := t.TempDir()
	managedBinDirectory := t.TempDir()
	pathCapturePath := filepath.Join(t.TempDir(), "path.txt")

	demoScript := "#!/bin/bash\nprintf '%s' \"$PATH\" > " + pathCapturePath + "\n"
	if err := os.WriteFile(filepath.Join(scenarioDirectory, "demo_attack.sh"), []byte(demoScript), 0755); err != nil {
		t.Fatal(err)
	}

	runner := NewRunner(t.TempDir(), managedBinDirectory)
	if err := runner.RunDemo(scenarioDirectory, RunOptions{}); err != nil {
		t.Fatalf("RunDemo() error = %v", err)
	}

	capturedPath, err := os.ReadFile(pathCapturePath)
	if err != nil {
		t.Fatal(err)
	}
	firstPathEntry := strings.Split(string(capturedPath), string(os.PathListSeparator))[0]
	if firstPathEntry != managedBinDirectory {
		t.Fatalf("first PATH entry = %q, want managed bin dir %q (PATH=%s)", firstPathEntry, managedBinDirectory, capturedPath)
	}
}
