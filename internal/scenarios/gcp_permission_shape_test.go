package scenarios

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// gcpLabIDs is the complete set of GCP scenarios, by pathfinding-cloud ID.
// TestGCPLabsCloudDetection fails if a scenario exists on disk that is not
// listed here, so a new GCP lab cannot be added without shape-test coverage.
var gcpLabIDs = []string{
	"gcp-cloudbuild-001",
	"gcp-cloudfunctionsv1-001",
	"gcp-cloudfunctionsv1-002",
	"gcp-cloudrunservicefunctions-001",
	"gcp-cloudrunservicefunctions-002",
	"gcp-cloudrunserviceimages-001",
	"gcp-cloudrunserviceimages-002",
	"gcp-cloudscheduler-001",
	"gcp-cloudscheduler-002",
	"gcp-cloudtasks-001",
	"gcp-cloudtasks-002",
	"gcp-compute-001",
	"gcp-compute-002",
	"gcp-compute-003",
	"gcp-inframanager-001",
	"gcp-iam-001",
	"gcp-iam-002",
	"gcp-iam-003",
}

const gcpLabsBase = "../../modules/scenarios/gcp/"

// gcpLabScenarioPath resolves a lab's scenario.yaml from its ID, so the test
// does not hardcode the (long, technique-encoding) directory names.
func gcpLabScenarioPath(t *testing.T, id string) string {
	t.Helper()
	matches, err := filepath.Glob(gcpLabsBase + "single-account/*/*/" + id + "-*/scenario.yaml")
	if err != nil {
		t.Fatalf("%s: bad glob: %v", id, err)
	}
	if len(matches) != 1 {
		t.Fatalf("%s: expected exactly one scenario.yaml, found %d (%v)", id, len(matches), matches)
	}
	return matches[0]
}

// eliminatedGcloudMechanics are permissions that --build-service-account
// removes from the gcloud functions deploy flow. They must not be granted by
// Terraform NOR listed in scenario.yaml helpful.
var eliminatedGcloudMechanics = []string{
	"cloudbuild.builds.get",
	"resourcemanager.projects.getIamPolicy",
	"run.services.getIamPolicy",
	"run.services.setIamPolicy",
}

// loadGCPLab loads one GCP scenario by its pathfinding-cloud ID.
func loadGCPLab(t *testing.T, id string) *Scenario {
	t.Helper()
	s, err := LoadFromFile(gcpLabScenarioPath(t, id))
	if err != nil {
		t.Fatalf("%s: failed to load scenario.yaml: %v", id, err)
	}
	if s.Cloud != "gcp" {
		t.Errorf("%s: Cloud = %q, want \"gcp\"", id, s.Cloud)
	}
	return s
}

func requiredPerms(s *Scenario) map[string]string {
	out := map[string]string{}
	for _, pe := range s.Permissions.Required {
		for _, p := range pe.Permissions {
			out[p.Permission] = p.Purpose
		}
	}
	return out
}

func helpfulPerms(s *Scenario) map[string]string {
	out := map[string]string{}
	for _, pe := range s.Permissions.Helpful {
		for _, p := range pe.Permissions {
			out[p.Permission] = p.Purpose
		}
	}
	return out
}

// TestGCPLabsCloudDetection ensures every scenario under modules/scenarios/gcp
// is derived as cloud "gcp" and that no GCP lab exists on disk without being
// listed in gcpLabIDs (and therefore covered by this shape test).
func TestGCPLabsCloudDetection(t *testing.T) {
	for _, id := range gcpLabIDs {
		loadGCPLab(t, id)
	}

	onDiskCount := 0
	walkErr := filepath.WalkDir(gcpLabsBase, func(path string, entry os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if !entry.IsDir() && entry.Name() == "scenario.yaml" {
			onDiskCount++
		}
		return nil
	})
	if walkErr != nil {
		t.Fatalf("failed to walk %s: %v", gcpLabsBase, walkErr)
	}
	if onDiskCount != len(gcpLabIDs) {
		t.Errorf("found %d GCP scenario.yaml files on disk but gcpLabIDs lists %d; add the new lab to gcpLabIDs", onDiskCount, len(gcpLabIDs))
	}
}

// TestGCPRequiredShape verifies the "required" set: the minimum permissions the
// technique needs, with direct raw-API requests and no tooling overhead.
//
// LRO polling (cloudfunctions.operations.get / run.operations.get) is required
// only when the attack depends on the operation's result. These labs either
// exfiltrate the token from a startup thread before the operation completes, or
// follow up with a call that can simply be retried, so polling is a demo
// convenience: it belongs under helpful and must NOT be required. Its purpose
// must say why it is not strictly required.
func TestGCPRequiredShape(t *testing.T) {
	t.Run("startup-thread labs list LRO polling as helpful, not required", func(t *testing.T) {
		labToPollingPermission := map[string]string{
			"gcp-cloudfunctionsv1-001":         "cloudfunctions.operations.get",
			"gcp-cloudfunctionsv1-002":         "cloudfunctions.operations.get",
			"gcp-cloudrunservicefunctions-001": "cloudfunctions.operations.get",
			"gcp-cloudrunservicefunctions-002": "cloudfunctions.operations.get",
			"gcp-cloudrunserviceimages-001":    "run.operations.get",
			"gcp-cloudrunserviceimages-002":    "run.operations.get",
		}
		for id, pollingPermission := range labToPollingPermission {
			scenario := loadGCPLab(t, id)
			if _, inRequired := requiredPerms(scenario)[pollingPermission]; inRequired {
				t.Errorf("%s: %s is in permissions.required, but the technique completes without waiting for the operation; list it under helpful", id, pollingPermission)
			}
			purpose, inHelpful := helpfulPerms(scenario)[pollingPermission]
			if !inHelpful {
				t.Errorf("%s: %s missing from permissions.helpful (the demo polls the LRO)", id, pollingPermission)
				continue
			}
			if !strings.Contains(strings.ToLower(purpose), "not strictly required") {
				t.Errorf("%s: %s is helpful, so its purpose must say it is \"not strictly required\" and why (got: %s)", id, pollingPermission, purpose)
			}
		}
	})

	t.Run("iam-001 requires only getAccessToken", func(t *testing.T) {
		req := requiredPerms(loadGCPLab(t, "gcp-iam-001"))
		if len(req) != 1 {
			t.Errorf("gcp-iam-001: got %d required permissions, want 1 (%v)", len(req), req)
		}
		if _, ok := req["iam.serviceAccounts.getAccessToken"]; !ok {
			t.Errorf("gcp-iam-001: iam.serviceAccounts.getAccessToken missing from permissions.required")
		}
	})
}

// TestGCPHelpfulGrantedInTerraform verifies the Terraform side of the shape:
// the starting SA holds exactly two project-level custom roles — `_required`
// (mirroring permissions.required 1:1) and `_help` (mirroring permissions.helpful
// 1:1: gcloud mechanics + recon). Every permission declared in scenario.yaml
// required/helpful must appear in the module's main.tf, and the helpful role
// must use the _help suffix (not the pre-2026-11 _mech/_gcloud_mechanic form).
func TestGCPHelpfulGrantedInTerraform(t *testing.T) {
	for _, id := range gcpLabIDs {
		s := loadGCPLab(t, id)

		mainTf := filepath.Join(filepath.Dir(gcpLabScenarioPath(t, id)), "main.tf")
		tfBytes, err := os.ReadFile(mainTf)
		if err != nil {
			t.Fatalf("%s: failed to read main.tf: %v", id, err)
		}
		tf := string(tfBytes)

		for perm := range requiredPerms(s) {
			if !strings.Contains(tf, fmt.Sprintf("%q", perm)) {
				t.Errorf("%s: required permission %s declared in scenario.yaml but absent from main.tf", id, perm)
			}
		}
		for perm := range helpfulPerms(s) {
			if !strings.Contains(tf, fmt.Sprintf("%q", perm)) {
				t.Errorf("%s: helpful permission %s declared in scenario.yaml but NOT granted in main.tf — helpful (gcloud mechanics + recon) must be granted via the _help role", id, perm)
			}
		}

		if strings.Contains(tf, "_mech\"") || strings.Contains(tf, "_gcloud_mechanic\"") {
			t.Errorf("%s: main.tf still uses the pre-2026-11 _mech/_gcloud_mechanic role — rename to _help and fold in the recon permissions", id)
		}
	}
}

// TestGCPGcloudMechanicShape verifies the gcloud-mechanic set: permissions
// needed only when the demo runs via `gcloud` (default mode) but not with the
// raw API. They live in permissions.helpful with a purpose that explicitly
// identifies them as gcloud-only ("gcloud", "only", "not needed with the raw
// API") so validators and readers can distinguish them from recon permissions.
func TestGCPGcloudMechanicShape(t *testing.T) {
	for _, id := range []string{"gcp-cloudfunctionsv1-001", "gcp-cloudfunctionsv1-002", "gcp-cloudrunservicefunctions-001", "gcp-cloudrunservicefunctions-002"} {
		s := loadGCPLab(t, id)
		helpful := helpfulPerms(s)

		for _, perm := range []string{"cloudfunctions.functions.get", "resourcemanager.projects.get"} {
			purpose, ok := helpful[perm]
			if !ok {
				t.Errorf("%s: gcloud-mechanic %s missing from permissions.helpful", id, perm)
				continue
			}
			lower := strings.ToLower(purpose)
			// Marker wording per SCHEMA.md: "gcloud" + "only" + "not needed
			// with the raw API" (or equivalent, e.g. "raw PATCH API").
			for _, marker := range []string{"gcloud", "only", "not needed with the raw"} {
				if !strings.Contains(lower, marker) {
					t.Errorf("%s: purpose of %s must contain %q (got: %s)", id, perm, marker, purpose)
				}
			}
		}

		for _, perm := range eliminatedGcloudMechanics {
			if _, ok := helpful[perm]; ok {
				t.Errorf("%s: eliminated gcloud mechanic %s still listed in helpful (--build-service-account removes it; the lab does not grant it)", id, perm)
			}
		}
	}

	// gcp-iam-001 uses only lightweight gcloud calls (print-access-token) that
	// make no extra permissioned API calls, so it has no gcloud mechanics:
	// none of its helpful purposes may read as gcloud-only overhead.
	t.Run("iam-001 has no gcloud mechanics", func(t *testing.T) {
		for perm, purpose := range helpfulPerms(loadGCPLab(t, "gcp-iam-001")) {
			lower := strings.ToLower(purpose)
			if strings.Contains(lower, "gcloud") && strings.Contains(lower, "only") {
				t.Errorf("gcp-iam-001: %s purpose reads as gcloud-only mechanic (got: %s) — print-access-token makes no extra permissioned calls", perm, purpose)
			}
		}
	})
}
