package terraform

import (
	"reflect"
	"testing"
)

func TestEnvWithBinDirOnPathPrependsBinDir(t *testing.T) {
	originalEnvironment := []string{"HOME=/root", "PATH=/usr/local/bin:/usr/bin", "TERM=xterm"}

	updatedEnvironment := EnvWithBinDirOnPath(originalEnvironment, "/root/.plabs/bin")

	want := []string{"HOME=/root", "PATH=/root/.plabs/bin:/usr/local/bin:/usr/bin", "TERM=xterm"}
	if !reflect.DeepEqual(updatedEnvironment, want) {
		t.Fatalf("EnvWithBinDirOnPath() = %v, want %v", updatedEnvironment, want)
	}
	if originalEnvironment[1] != "PATH=/usr/local/bin:/usr/bin" {
		t.Fatalf("EnvWithBinDirOnPath() mutated its input: %v", originalEnvironment)
	}
}

func TestEnvWithBinDirOnPathAddsPathWhenMissing(t *testing.T) {
	updatedEnvironment := EnvWithBinDirOnPath([]string{"HOME=/root"}, "/root/.plabs/bin")

	want := []string{"HOME=/root", "PATH=/root/.plabs/bin"}
	if !reflect.DeepEqual(updatedEnvironment, want) {
		t.Fatalf("EnvWithBinDirOnPath() = %v, want %v", updatedEnvironment, want)
	}
}

func TestEnvWithBinDirOnPathHandlesEmptyPath(t *testing.T) {
	updatedEnvironment := EnvWithBinDirOnPath([]string{"PATH="}, "/root/.plabs/bin")

	want := []string{"PATH=/root/.plabs/bin"}
	if !reflect.DeepEqual(updatedEnvironment, want) {
		t.Fatalf("EnvWithBinDirOnPath() = %v, want %v", updatedEnvironment, want)
	}
}
