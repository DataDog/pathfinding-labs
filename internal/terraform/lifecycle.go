package terraform

import "fmt"

// RunnerInterface is the subset of Runner methods needed for per-scenario lifecycle operations.
// It is also implemented by the mockRunner in tests.
type RunnerInterface interface {
	Init() error
	IsInitialized() bool
	Apply(autoApprove bool) error
	ApplyTarget(target string, autoApprove bool) error
}

// ApplyScenarioTargets applies specific terraform module targets. It initializes
// terraform first if needed. Targets should be in the form "module.name[0]".
func ApplyScenarioTargets(r RunnerInterface, targets []string, autoApprove bool) error {
	if len(targets) == 0 {
		return nil
	}

	if !r.IsInitialized() {
		if err := r.Init(); err != nil {
			return fmt.Errorf("terraform init failed: %w", err)
		}
	}

	for _, target := range targets {
		if err := r.ApplyTarget(target, autoApprove); err != nil {
			return fmt.Errorf("failed to apply %s: %w", target, err)
		}
	}
	return nil
}

// DestroyScenarioTargets removes specific terraform module targets by applying with
// their count set to 0 (caller must disable the scenario in tfvars before calling).
// This uses ApplyTarget so terraform reconciles the count-based removal cleanly.
func DestroyScenarioTargets(r RunnerInterface, targets []string, autoApprove bool) error {
	if len(targets) == 0 {
		return nil
	}

	if !r.IsInitialized() {
		if err := r.Init(); err != nil {
			return fmt.Errorf("terraform init failed: %w", err)
		}
	}

	for _, target := range targets {
		if err := r.ApplyTarget(target, autoApprove); err != nil {
			return fmt.Errorf("failed to destroy %s: %w", target, err)
		}
	}
	return nil
}
