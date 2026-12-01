package scenarios

import "testing"

// TestDeriveCloud pins down how a scenario's cloud is read from its directory
// path, including the legacy un-prefixed layout that older checkouts still use.
func TestDeriveCloud(t *testing.T) {
	testCases := []struct {
		name          string
		dirPath       string
		expectedCloud string
	}{
		{"aws prefixed path", "/repo/modules/scenarios/aws/single-account/privesc-one-hop/to-admin/iam-002", "aws"},
		{"gcp prefixed path", "/repo/modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-iam-001", "gcp"},
		{"azure prefixed path", "/repo/modules/scenarios/azure/single-account/foo", "azure"},
		{"legacy path with no cloud segment defaults to aws", "/repo/modules/scenarios/single-account/privesc-one-hop/to-admin/iam-002", "aws"},
		{"a scenario directory literally named gcp deeper in the tree is not a cloud", "/repo/modules/scenarios/aws/ctf/gcp", "aws"},
	}

	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			actualCloud := deriveCloud(testCase.dirPath)
			if actualCloud != testCase.expectedCloud {
				t.Errorf("deriveCloud(%q) = %q, want %q", testCase.dirPath, actualCloud, testCase.expectedCloud)
			}
		})
	}
}
