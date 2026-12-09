package terraform

import (
	"archive/zip"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
)

const (
	// TerraformVersion is the version plabs downloads and manages.
	// Update terraformChecksums with the signed release hashes whenever this version changes,
	// and bump TERRAFORM_VERSION and its linux hashes in the Dockerfile to match.
	TerraformVersion = "1.15.3"
	// TerraformBaseURL is the base URL for downloading terraform
	TerraformBaseURL = "https://releases.hashicorp.com/terraform"
)

// SHA-256 values are from the signed Terraform 1.15.3 release manifest.
var terraformChecksums = map[string]string{
	"darwin/amd64":  "448e89a455e854941bd7e1396ba6ca46e92dd7e0ed1cc11d4da4cab637606d8a",
	"darwin/arm64":  "b97101c62c11eebd176e83cd42a313336200d54fdd18ce7770f65a5bfb0ab098",
	"freebsd/386":   "14b097e245f023701b32bb3b620df50f8c2a27a0439d0b17f3505b27e5f33958",
	"freebsd/amd64": "0adec5ee9a0f9ad0c2b597aefb1d9373ecbc578a9286177ad26f9ed0c1ae740d",
	"freebsd/arm":   "8f323573443839f4d364c9f3a23520b6d6b260aa62c85060e903908e715962cd",
	"linux/386":     "f9e24d9ccbfd5a29a768b2a5cf3ae531363fc8e05a5d1ebb16b42854167b073c",
	"linux/amd64":   "c3d4b579064745a5f7e918125db23b12ba52a8a7287adb9f32c49d637e02e3bf",
	"linux/arm":     "17e75bf2abb1dc5283e12855a30eb68c4feb14794a94d4cae912f2245115f377",
	"linux/arm64":   "9824eb010b835b2c872440a337a69acfa1782d36c24d3c09fe5defe75defc511",
	"openbsd/386":   "c81d0c77f859eb23eb876d4879371de2bec235b7f28056fb97d796b8291c7f4c",
	"openbsd/amd64": "4ac124161b06ec3001e2bb1c0838060018a6e18325dd34d387da32b2ae6c7fea",
	"solaris/amd64": "0e790c9d732e02da7b22ab3c226a6909013a7dae01f172df3062a00089c257d8",
	"windows/386":   "74cc3c2c771e95a7a8fd2e8ccb6610174c9e5f779aea9814d42762a373c30d98",
	"windows/amd64": "b9da8df3d92402551c86b8956be30fb87f600245321d2b31751afcf37218018c",
	"windows/arm64": "e4deb6e0aa7739ed8e45032a450731cc4dd7fc09bcdf61f977c881919f7cb3c3",
}

// Installer handles terraform binary installation
type Installer struct {
	binDir     string
	httpClient *http.Client
}

// NewInstaller creates a new terraform installer
func NewInstaller(binDir string) *Installer {
	return &Installer{binDir: binDir, httpClient: http.DefaultClient}
}

// GetTerraformPath returns the path to the plabs-managed terraform binary.
// plabs always uses its own binary to avoid interference from system terraform
// wrappers (e.g. tfenv) that may not be configured on the user's machine.
func (i *Installer) GetTerraformPath() (string, error) {
	plabsTf := filepath.Join(i.binDir, "terraform")
	if runtime.GOOS == "windows" {
		plabsTf += ".exe"
	}

	if _, err := os.Stat(plabsTf); err == nil {
		return plabsTf, nil
	}

	return "", fmt.Errorf("terraform not found; run 'plabs init' to install it")
}

// InstallResult describes what EnsureInstalled did.
type InstallResult int

const (
	InstallResultAlreadyCurrent InstallResult = iota
	InstallResultUpdated
	InstallResultFreshInstall
)

// EnsureInstalled makes sure the plabs-managed terraform binary is available and
// matches TerraformVersion, downloading it if missing or outdated.
// It never prints to stdout so it is safe to call from a TUI goroutine.
// The InstallResult return value lets callers surface status to the user.
func (i *Installer) EnsureInstalled() (string, InstallResult, error) {
	if path, err := i.GetTerraformPath(); err == nil {
		if i.isCorrectVersion(path) {
			return path, InstallResultAlreadyCurrent, nil
		}
		path, err = i.Download()
		return path, InstallResultUpdated, err
	}

	path, err := i.Download()
	return path, InstallResultFreshInstall, err
}

// isCorrectVersion returns true when the binary at path reports TerraformVersion.
func (i *Installer) isCorrectVersion(path string) bool {
	return i.installedVersion(path) == TerraformVersion
}

// installedVersion returns the short version string (e.g. "1.15.3") from the
// binary at path, or "" if it cannot be determined.
func (i *Installer) installedVersion(path string) string {
	cmd := exec.Command(path, "version", "-json")
	out, err := cmd.Output()
	if err != nil {
		// Fall back to plain version output
		cmd = exec.Command(path, "version")
		out, err = cmd.Output()
		if err != nil {
			return ""
		}
		// First line looks like "Terraform v1.15.3"
		line := strings.SplitN(string(out), "\n", 2)[0]
		line = strings.TrimPrefix(strings.TrimSpace(line), "Terraform v")
		return strings.TrimSpace(line)
	}

	// JSON output: {"terraform_version":"1.15.3",...}
	var result struct {
		Version string `json:"terraform_version"`
	}
	if err := json.Unmarshal(out, &result); err != nil {
		return ""
	}
	return result.Version
}

// Download downloads and installs terraform to the bin directory
func (i *Installer) Download() (string, error) {
	// Ensure bin directory exists
	if err := os.MkdirAll(i.binDir, 0755); err != nil {
		return "", fmt.Errorf("failed to create bin directory: %w", err)
	}

	// Determine OS and architecture
	goos := runtime.GOOS
	goarch := runtime.GOARCH

	// Only download platform archives published for TerraformVersion.
	expectedChecksum, supported := terraformChecksums[goos+"/"+goarch]
	if !supported {
		return "", fmt.Errorf("unsupported Terraform platform: %s/%s", goos, goarch)
	}

	// Construct download URL
	filename := fmt.Sprintf("terraform_%s_%s_%s.zip", TerraformVersion, goos, goarch)
	url := fmt.Sprintf("%s/%s/%s", TerraformBaseURL, TerraformVersion, filename)

	// Download the zip file
	client := i.httpClient
	if client == nil {
		client = http.DefaultClient
	}
	resp, err := client.Get(url)
	if err != nil {
		return "", fmt.Errorf("failed to download terraform: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("failed to download terraform: HTTP %d", resp.StatusCode)
	}

	// Create temporary file for the zip
	tmpFile, err := os.CreateTemp("", "terraform-*.zip")
	if err != nil {
		return "", fmt.Errorf("failed to create temp file: %w", err)
	}
	defer os.Remove(tmpFile.Name())
	defer tmpFile.Close()

	// Hash the archive while saving it, then verify it before extraction.
	hasher := sha256.New()
	if _, err := io.Copy(io.MultiWriter(tmpFile, hasher), resp.Body); err != nil {
		return "", fmt.Errorf("failed to save download: %w", err)
	}
	actualChecksum := hex.EncodeToString(hasher.Sum(nil))
	if actualChecksum != expectedChecksum {
		return "", fmt.Errorf("terraform checksum mismatch for %s", filename)
	}

	// Extract the binary
	tfPath := filepath.Join(i.binDir, "terraform")
	if runtime.GOOS == "windows" {
		tfPath += ".exe"
	}

	if err := i.extractZip(tmpFile.Name(), tfPath); err != nil {
		return "", fmt.Errorf("failed to extract terraform: %w", err)
	}

	// Make executable
	if err := os.Chmod(tfPath, 0755); err != nil {
		return "", fmt.Errorf("failed to make terraform executable: %w", err)
	}

	return tfPath, nil
}

// extractZip extracts the terraform binary from a zip file
func (i *Installer) extractZip(zipPath, destPath string) error {
	r, err := zip.OpenReader(zipPath)
	if err != nil {
		return err
	}
	defer r.Close()

	for _, f := range r.File {
		// Only extract the terraform binary
		if strings.HasPrefix(f.Name, "terraform") {
			rc, err := f.Open()
			if err != nil {
				return err
			}

			outFile, err := os.Create(destPath)
			if err != nil {
				rc.Close()
				return err
			}

			_, err = io.Copy(outFile, rc)
			rc.Close()
			outFile.Close()

			if err != nil {
				return err
			}
			return nil
		}
	}

	return fmt.Errorf("terraform binary not found in zip")
}

// GetVersion returns the version of the installed terraform
func (i *Installer) GetVersion() (string, error) {
	path, err := i.GetTerraformPath()
	if err != nil {
		return "", err
	}

	cmd := exec.Command(path, "version", "-json")
	out, err := cmd.Output()
	if err != nil {
		// Fall back to non-JSON version
		cmd = exec.Command(path, "version")
		out, err = cmd.Output()
		if err != nil {
			return "", err
		}
		// Parse first line
		lines := strings.Split(string(out), "\n")
		if len(lines) > 0 {
			return strings.TrimSpace(lines[0]), nil
		}
	}

	return strings.TrimSpace(string(out)), nil
}

// IsInstalled returns true if terraform is available
func (i *Installer) IsInstalled() bool {
	_, err := i.GetTerraformPath()
	return err == nil
}
