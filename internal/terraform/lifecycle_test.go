package terraform

import (
	"errors"
	"testing"
)

// mockRunner is a test double for RunnerInterface
type mockRunner struct {
	initCalled      bool
	isInitialized   bool
	appliedTargets  []string
	applyTargetErr  error
	applyAllCalled  bool
	applyAllErr     error
}

func (m *mockRunner) Init() error {
	m.initCalled = true
	return nil
}

func (m *mockRunner) IsInitialized() bool {
	return m.isInitialized
}

func (m *mockRunner) Apply(autoApprove bool) error {
	m.applyAllCalled = true
	return m.applyAllErr
}

func (m *mockRunner) ApplyTarget(target string, autoApprove bool) error {
	m.appliedTargets = append(m.appliedTargets, target)
	return m.applyTargetErr
}

// TestApplyScenarioTargets verifies that ApplyScenarioTargets calls runner.ApplyTarget
// for each target in order, passing autoApprove through.
func TestApplyScenarioTargets(t *testing.T) {
	targets := []string{
		"module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0]",
		"module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0]",
	}

	mock := &mockRunner{isInitialized: true}
	err := ApplyScenarioTargets(mock, targets, true)
	if err != nil {
		t.Fatalf("ApplyScenarioTargets returned error: %v", err)
	}

	if len(mock.appliedTargets) != 2 {
		t.Fatalf("expected 2 ApplyTarget calls, got %d", len(mock.appliedTargets))
	}
	for i, want := range targets {
		if mock.appliedTargets[i] != want {
			t.Errorf("call %d: ApplyTarget got %q, want %q", i, mock.appliedTargets[i], want)
		}
	}
}

// TestApplyScenarioTargetsInitWhenNeeded verifies that Init is called when terraform
// is not yet initialized before applying scenario targets.
func TestApplyScenarioTargetsInitWhenNeeded(t *testing.T) {
	mock := &mockRunner{isInitialized: false}
	targets := []string{"module.some_scenario[0]"}

	err := ApplyScenarioTargets(mock, targets, true)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if !mock.initCalled {
		t.Error("expected Init() to be called when terraform is not initialized")
	}
	if len(mock.appliedTargets) != 1 {
		t.Errorf("expected 1 ApplyTarget call, got %d", len(mock.appliedTargets))
	}
}

// TestApplyScenarioTargetsEmptyList verifies that passing no targets is a no-op.
func TestApplyScenarioTargetsEmptyList(t *testing.T) {
	mock := &mockRunner{isInitialized: true}

	err := ApplyScenarioTargets(mock, nil, true)
	if err != nil {
		t.Fatalf("unexpected error for empty target list: %v", err)
	}
	if len(mock.appliedTargets) != 0 {
		t.Errorf("expected no ApplyTarget calls, got %d", len(mock.appliedTargets))
	}
}

// TestApplyScenarioTargetsErrorPropagation verifies that an error from ApplyTarget
// is returned to the caller.
func TestApplyScenarioTargetsErrorPropagation(t *testing.T) {
	sentinel := errors.New("apply failed")
	mock := &mockRunner{
		isInitialized:  true,
		applyTargetErr: sentinel,
	}
	targets := []string{"module.some_scenario[0]"}

	err := ApplyScenarioTargets(mock, targets, true)
	if !errors.Is(err, sentinel) {
		t.Errorf("expected sentinel error, got: %v", err)
	}
}

// TestDestroyScenarioTargets verifies that DestroyScenarioTargets disables a scenario
// by applying with the module set to count=0, meaning it calls ApplyTarget (not raw destroy)
// for each target so terraform reconciles the count-based removal.
func TestDestroyScenarioTargets(t *testing.T) {
	targets := []string{
		"module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0]",
	}

	mock := &mockRunner{isInitialized: true}
	err := DestroyScenarioTargets(mock, targets, true)
	if err != nil {
		t.Fatalf("DestroyScenarioTargets returned error: %v", err)
	}

	// DestroyScenarioTargets uses ApplyTarget (count=0 in tfvars → apply removes the module)
	if len(mock.appliedTargets) != 1 {
		t.Fatalf("expected 1 ApplyTarget call, got %d", len(mock.appliedTargets))
	}
	if mock.appliedTargets[0] != targets[0] {
		t.Errorf("ApplyTarget got %q, want %q", mock.appliedTargets[0], targets[0])
	}
}

// TestDestroyScenarioTargetsMultiple verifies multiple targets are all applied.
func TestDestroyScenarioTargetsMultiple(t *testing.T) {
	targets := []string{
		"module.scenario_a[0]",
		"module.scenario_b[0]",
		"module.scenario_c[0]",
	}

	mock := &mockRunner{isInitialized: true}
	err := DestroyScenarioTargets(mock, targets, true)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}

	if len(mock.appliedTargets) != 3 {
		t.Errorf("expected 3 ApplyTarget calls, got %d", len(mock.appliedTargets))
	}
}

// TestDestroyScenarioTargetsErrorPropagation verifies errors propagate correctly.
func TestDestroyScenarioTargetsErrorPropagation(t *testing.T) {
	sentinel := errors.New("apply failed during destroy")
	mock := &mockRunner{
		isInitialized:  true,
		applyTargetErr: sentinel,
	}
	targets := []string{"module.some_scenario[0]"}

	err := DestroyScenarioTargets(mock, targets, true)
	if !errors.Is(err, sentinel) {
		t.Errorf("expected sentinel error, got: %v", err)
	}
}
