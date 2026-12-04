package tui

import (
	"os"
	"path/filepath"
	"regexp"
	"sort"
)

var (
	// moduleBlockStart matches the opening line of a root-level module block.
	moduleBlockStart = regexp.MustCompile(`(?m)^module\s+"([^"]+)"\s*\{`)
	// attackerProviderPassthrough matches a module's `aws.attacker = aws.attacker`
	// provider mapping, which is how scenarios opt in to the attacker account.
	attackerProviderPassthrough = regexp.MustCompile(`aws\.attacker\s*=\s*aws\.attacker`)
)

// modulesUsingAttackerProvider returns the names of root modules in main.tf
// that are wired to the aws.attacker provider.
func modulesUsingAttackerProvider(terraformDir string) (map[string]bool, error) {
	content, err := os.ReadFile(filepath.Join(terraformDir, "main.tf"))
	if err != nil {
		return nil, err
	}
	text := string(content)

	starts := moduleBlockStart.FindAllStringSubmatchIndex(text, -1)
	usesAttacker := make(map[string]bool)
	for i, loc := range starts {
		blockEnd := len(text)
		if i+1 < len(starts) {
			blockEnd = starts[i+1][0]
		}
		name := text[loc[2]:loc[3]]
		if attackerProviderPassthrough.MatchString(text[loc[0]:blockEnd]) {
			usesAttacker[name] = true
		}
	}
	return usesAttacker, nil
}

// deployedAttackerModules returns the sorted names of deployed modules whose
// resources live in the attacker account (per the aws.attacker provider).
// Moving the attacker provider to a different account while any of these
// exist makes Terraform lose track of them (reads 403 against the old account,
// then tries to recreate globally-unique resources that still exist).
func (m *Model) deployedAttackerModules() []string {
	if m.tfRunner == nil || !m.tfRunner.IsInitialized() {
		return nil
	}
	usesAttacker, err := modulesUsingAttackerProvider(m.paths.TerraformDir)
	if err != nil {
		return nil
	}

	var affected []string
	for moduleName := range m.tfRunner.GetDeployedModules() {
		// attacker_environment itself is the account bootstrap, not a scenario
		if usesAttacker[moduleName] && moduleName != "attacker_environment" {
			affected = append(affected, moduleName)
		}
	}
	sort.Strings(affected)
	return affected
}
