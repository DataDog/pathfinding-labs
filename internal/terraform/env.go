package terraform

import (
	"os"
	"strings"
)

// EnvWithBinDirOnPath returns a copy of environment with binDir prepended to PATH,
// so any `terraform` a subprocess runs (including the `terraform output` calls in
// demo and cleanup scripts) resolves to the plabs-managed binary rather than
// whatever terraform the system has installed (e.g. a tfenv wrapper or an older
// release). The input slice is not modified.
func EnvWithBinDirOnPath(environment []string, binDir string) []string {
	updatedEnvironment := make([]string, len(environment))
	copy(updatedEnvironment, environment)

	for index, entry := range updatedEnvironment {
		if !strings.HasPrefix(entry, "PATH=") {
			continue
		}
		existingPath := strings.TrimPrefix(entry, "PATH=")
		if existingPath == "" {
			updatedEnvironment[index] = "PATH=" + binDir
		} else {
			updatedEnvironment[index] = "PATH=" + binDir + string(os.PathListSeparator) + existingPath
		}
		return updatedEnvironment
	}

	// No PATH at all: the managed bin dir is the only place to look.
	return append(updatedEnvironment, "PATH="+binDir)
}
