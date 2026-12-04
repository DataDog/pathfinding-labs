package tui

import (
	"os"
	"path/filepath"
	"testing"
)

func TestModulesUsingAttackerProvider(t *testing.T) {
	dir := t.TempDir()
	mainTF := `module "uses_attacker" {
  providers = {
    aws          = aws.prod
    aws.attacker = aws.attacker
  }
}

module "prod_only" {
  providers = {
    aws = aws.prod
  }
}
`
	if err := os.WriteFile(filepath.Join(dir, "main.tf"), []byte(mainTF), 0644); err != nil {
		t.Fatal(err)
	}
	got, err := modulesUsingAttackerProvider(dir)
	if err != nil {
		t.Fatal(err)
	}
	if !got["uses_attacker"] || got["prod_only"] {
		t.Fatalf("unexpected result: %v", got)
	}
}
