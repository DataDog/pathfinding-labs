package scenarios

import (
	"testing"
)

func TestTerraformTarget(t *testing.T) {
	tests := []struct {
		name         string
		variableName string
		wantTarget   string
		wantModule   string
	}{
		{
			name:         "one-hop to-admin scenario",
			variableName: "enable_single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey",
			wantTarget:   "module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0]",
			wantModule:   "single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey",
		},
		{
			name:         "self-escalation scenario",
			variableName: "enable_single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy",
			wantTarget:   "module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0]",
			wantModule:   "single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy",
		},
		{
			name:         "cross-account scenario",
			variableName: "enable_cross_account_dev_to_prod_simple_role_assumption",
			wantTarget:   "module.cross_account_dev_to_prod_simple_role_assumption[0]",
			wantModule:   "cross_account_dev_to_prod_simple_role_assumption",
		},
		{
			name:         "tool-testing scenario",
			variableName: "enable_tool_testing_resource_policy_bypass",
			wantTarget:   "module.tool_testing_resource_policy_bypass[0]",
			wantModule:   "tool_testing_resource_policy_bypass",
		},
		{
			name:         "toxic-combo scenario",
			variableName: "enable_single_account_cspm_toxic_combo_public_lambda_with_admin",
			wantTarget:   "module.single_account_cspm_toxic_combo_public_lambda_with_admin[0]",
			wantModule:   "single_account_cspm_toxic_combo_public_lambda_with_admin",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			s := &Scenario{}
			s.Terraform.VariableName = tt.variableName

			gotTarget := s.TerraformTarget()
			if gotTarget != tt.wantTarget {
				t.Errorf("TerraformTarget() = %q, want %q", gotTarget, tt.wantTarget)
			}

			gotModule := s.TerraformModuleName()
			if gotModule != tt.wantModule {
				t.Errorf("TerraformModuleName() = %q, want %q", gotModule, tt.wantModule)
			}
		})
	}
}

func TestTerraformTargetEmptyVariableName(t *testing.T) {
	s := &Scenario{}
	// VariableName is empty
	if got := s.TerraformTarget(); got != "" {
		t.Errorf("TerraformTarget() with empty variable name = %q, want %q", got, "")
	}
	if got := s.TerraformModuleName(); got != "" {
		t.Errorf("TerraformModuleName() with empty variable name = %q, want %q", got, "")
	}
}
