package terraform

import (
	"archive/zip"
	"bytes"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

type roundTripperFunc func(*http.Request) (*http.Response, error)

func (f roundTripperFunc) RoundTrip(request *http.Request) (*http.Response, error) {
	return f(request)
}

func TestTerraformChecksumMatrixCoversPublishedTargets(t *testing.T) {
	want := []string{
		"darwin/amd64",
		"darwin/arm64",
		"freebsd/386",
		"freebsd/amd64",
		"freebsd/arm",
		"linux/386",
		"linux/amd64",
		"linux/arm",
		"linux/arm64",
		"openbsd/386",
		"openbsd/amd64",
		"solaris/amd64",
		"windows/386",
		"windows/amd64",
		"windows/arm64",
	}
	if len(terraformChecksums) != len(want) {
		t.Fatalf("got %d platform checksums, want %d", len(terraformChecksums), len(want))
	}
	for _, platform := range want {
		checksum, ok := terraformChecksums[platform]
		if !ok {
			t.Errorf("missing checksum for %s", platform)
			continue
		}
		if len(checksum) != 64 {
			t.Errorf("checksum for %s has length %d, want 64", platform, len(checksum))
		}
	}
	if _, ok := terraformChecksums["plan9/amd64"]; ok {
		t.Fatal("unsupported platform unexpectedly has a checksum")
	}
}

func TestDownloadRejectsChecksumMismatchBeforeExtract(t *testing.T) {
	var archive bytes.Buffer
	zipWriter := zip.NewWriter(&archive)
	file, err := zipWriter.Create("terraform")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := file.Write([]byte("synthetic terraform executable")); err != nil {
		t.Fatal(err)
	}
	if err := zipWriter.Close(); err != nil {
		t.Fatal(err)
	}

	platform := runtime.GOOS + "/" + runtime.GOARCH
	if _, ok := terraformChecksums[platform]; !ok {
		t.Skipf("no Terraform checksum for test host %s", platform)
	}
	expectedURL := fmt.Sprintf("%s/%s/terraform_%s_%s_%s.zip", TerraformBaseURL, TerraformVersion, TerraformVersion, runtime.GOOS, runtime.GOARCH)
	client := &http.Client{Transport: roundTripperFunc(func(request *http.Request) (*http.Response, error) {
		if request.URL.String() != expectedURL {
			t.Fatalf("requested %s, want %s", request.URL, expectedURL)
		}
		return &http.Response{
			StatusCode: http.StatusOK,
			Body:       io.NopCloser(bytes.NewReader(archive.Bytes())),
			Header:     make(http.Header),
			Request:    request,
		}, nil
	})}

	binDir := t.TempDir()
	installer := NewInstaller(binDir)
	installer.httpClient = client
	if _, err := installer.Download(); err == nil || !strings.Contains(err.Error(), "checksum mismatch") {
		t.Fatalf("Download() error = %v, want checksum mismatch", err)
	}

	terraformPath := filepath.Join(binDir, "terraform")
	if runtime.GOOS == "windows" {
		terraformPath += ".exe"
	}
	if _, err := os.Stat(terraformPath); !os.IsNotExist(err) {
		t.Fatalf("Terraform binary exists after checksum mismatch, stat error = %v", err)
	}
}
