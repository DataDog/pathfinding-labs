package cmd

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"strings"

	"github.com/fatih/color"
	"github.com/spf13/cobra"

	plabsaws "github.com/DataDog/pathfinding-labs/internal/aws"
	"github.com/DataDog/pathfinding-labs/internal/config"
	"github.com/DataDog/pathfinding-labs/internal/repo"
	"github.com/DataDog/pathfinding-labs/internal/scenarios"
	"github.com/DataDog/pathfinding-labs/internal/terraform"
)

var deployCmd = &cobra.Command{
	Use:     "apply [scenario-id ...]",
	Aliases: []string{"deploy"},
	Short:   "Apply enabled scenarios to AWS",
	Long: `Apply all enabled scenarios to your AWS account(s).

Optionally, pass one or more scenario IDs to apply only those scenarios:

  plabs apply iam-002
  plabs apply iam-002-to-admin lambda-001-to-bucket

When scenario IDs are given, only those modules are targeted (faster than a full apply).
Without IDs, all enabled scenarios are applied via a full 'terraform apply'.

You will be prompted for confirmation unless you use the --auto-approve flag.`,
	RunE: runDeploy,
}

var autoApprove bool

func init() {
	deployCmd.Flags().BoolVarP(&autoApprove, "auto-approve", "y", false, "Skip interactive approval")
}

func runDeploy(cmd *cobra.Command, args []string) error {
	paths, err := getWorkingPaths()
	if err != nil {
		return fmt.Errorf("failed to get paths: %w", err)
	}

	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("failed to load config: %w", err)
	}

	// Per-scenario mode: one or more scenario IDs provided as positional args.
	if len(args) > 0 {
		if err := validateAWSCredentials(cfg); err != nil {
			return err
		}
		return runDeployScenarios(args, paths, cfg)
	}

	// Validate AWS credentials before running terraform
	if err := validateAWSCredentials(cfg); err != nil {
		return err
	}

	// Detect which service-linked roles already exist in the prod account
	// so Terraform doesn't try to create duplicates
	slrStatus, err := plabsaws.DetectExistingServiceLinkedRoles(cfg.AWS.Prod.Profile)
	if err != nil {
		// Non-fatal: if detection fails, default to creating all SLRs (original behavior)
		fmt.Printf("Warning: could not detect existing service-linked roles: %v\n", err)
		fmt.Println("Terraform will attempt to create all service-linked roles.")
	} else {
		cfg.SLRFlags = &config.ServiceLinkedRoleFlags{
			CreateAutoScaling: !slrStatus.AutoScalingExists,
			CreateSpot:        !slrStatus.SpotExists,
			CreateAppRunner:   !slrStatus.AppRunnerExists,
			CreateMWAA:        !slrStatus.MWAAExists,
		}
	}

	// Sync tfvars from config before running terraform
	if err := cfg.SyncTFVars(paths.TerraformDir); err != nil {
		return fmt.Errorf("failed to sync tfvars: %w", err)
	}

	cyan := color.New(color.FgCyan).SprintFunc()
	yellow := color.New(color.FgYellow).SprintFunc()
	green := color.New(color.FgGreen).SprintFunc()
	dim := color.New(color.Faint).SprintFunc()

	// Create runner early so bootstrap can use it
	runner := terraform.NewRunner(paths.BinPath, paths.TerraformDir)

	// Bootstrap attacker IAM user if needed
	if cfg.HasAttackerAccount() && cfg.AWS.Attacker.Mode == "iam-user" && cfg.AWS.Attacker.IAMAccessKeyID == "" {
		fmt.Println()
		fmt.Println(cyan("Bootstrapping attacker account IAM admin user..."))
		fmt.Println()

		if err := bootstrapAttackerIAMUser(runner, cfg); err != nil {
			return fmt.Errorf("attacker IAM user bootstrap failed: %w", err)
		}

		// Re-sync tfvars now that bootstrap credentials are stored
		if err := cfg.SyncTFVars(paths.TerraformDir); err != nil {
			return fmt.Errorf("failed to sync tfvars after bootstrap: %w", err)
		}

		fmt.Println(green("Attacker IAM admin user bootstrapped successfully."))
		fmt.Println()
	}

	fmt.Println()
	fmt.Println(cyan("Applying Pathfinding Labs..."))

	// Show mode indicator only in dev mode
	if cfg.DevMode {
		fmt.Println()
		fmt.Printf("%s Running in dev mode: %s\n", yellow("!"), cfg.DevModePath)
	}
	fmt.Println()

	// Show enabled scenarios count from config
	enabledCount := len(cfg.Scenarios.Enabled)

	fmt.Printf("Enabled scenarios: %d\n", enabledCount)
	if enabledCount == 0 {
		fmt.Println(yellow("No scenarios are currently enabled."))
		fmt.Println("Running terraform apply to sync state (this may destroy previously enabled scenarios)...")
	}
	fmt.Println()

	// Show terraform directory
	fmt.Printf("%s Terraform directory: %s\n", dim("->"), paths.TerraformDir)
	fmt.Println()

	// Ensure terraform is initialized
	if !runner.IsInitialized() {
		fmt.Println("Running terraform init...")
		if err := runner.Init(); err != nil {
			return fmt.Errorf("terraform init failed: %w", err)
		}
		fmt.Println()
	}

	// Show what will be deployed
	fmt.Println("Running terraform plan...")
	fmt.Println()
	if err := runner.Plan(); err != nil {
		return fmt.Errorf("terraform plan failed: %w", err)
	}

	// Confirm unless auto-approve
	if !autoApprove {
		fmt.Println()
		fmt.Print(yellow("Do you want to apply these changes? [y/N]: "))

		reader := bufio.NewReader(os.Stdin)
		response, err := reader.ReadString('\n')
		if err != nil {
			return err
		}

		response = strings.ToLower(strings.TrimSpace(response))
		if response != "y" && response != "yes" {
			fmt.Println("Apply cancelled.")
			return nil
		}
	}

	// Apply
	fmt.Println()
	fmt.Println("Applying changes...")
	fmt.Println()

	if err := runner.Apply(true); err != nil {
		return fmt.Errorf("terraform apply failed: %w", err)
	}

	fmt.Println()
	fmt.Println(green("========================================================"))
	fmt.Println(green("  Apply complete!"))
	fmt.Println(green("========================================================"))
	fmt.Println()
	fmt.Printf("Run %s to see deployment status\n", cyan("plabs status"))
	fmt.Printf("Run %s to run a demo attack\n", cyan("plabs demo <scenario-id>"))
	fmt.Println()

	return nil
}

// runDeployScenarios applies specific scenarios by ID using terraform targeted apply.
// It enables each scenario in config, syncs tfvars, then runs a targeted apply.
func runDeployScenarios(ids []string, paths *repo.Paths, cfg *config.Config) error {
	cyan := color.New(color.FgCyan).SprintFunc()
	green := color.New(color.FgGreen).SprintFunc()

	targets, found, err := resolveAndEnableScenarios(ids, paths, cfg)
	if err != nil {
		return err
	}

	fmt.Println()
	fmt.Printf("%s Applying %d scenario(s):\n", cyan("->"), len(found))
	for _, s := range found {
		fmt.Printf("   %s (%s)\n", s.UniqueID(), s.TerraformTarget())
	}
	fmt.Println()

	runner := terraform.NewRunner(paths.BinPath, paths.TerraformDir)
	if err := terraform.ApplyScenarioTargets(runner, targets, autoApprove); err != nil {
		return err
	}

	fmt.Println()
	fmt.Println(green("========================================================"))
	fmt.Printf(green("  Applied %d scenario(s) successfully!\n"), len(found))
	fmt.Println(green("========================================================"))
	fmt.Println()
	return nil
}

// resolveAndEnableScenarios looks up scenario IDs, enables them in config, syncs tfvars,
// and returns the terraform targets and the resolved scenario list.
func resolveAndEnableScenarios(ids []string, paths *repo.Paths, cfg *config.Config) ([]string, []*scenarios.Scenario, error) {
	discovery := scenarios.NewDiscovery(paths.ScenariosPath())
	found, notFound, err := discovery.FindByIDs(ids)
	if err != nil {
		return nil, nil, fmt.Errorf("failed to find scenarios: %w", err)
	}
	if len(notFound) > 0 {
		return nil, nil, fmt.Errorf("scenario(s) not found: %s", strings.Join(notFound, ", "))
	}

	for _, s := range found {
		cfg.EnableScenario(s.Terraform.VariableName)
	}
	if err := cfg.Save(); err != nil {
		return nil, nil, fmt.Errorf("failed to save config: %w", err)
	}
	if err := cfg.SyncTFVars(paths.TerraformDir); err != nil {
		return nil, nil, fmt.Errorf("failed to sync tfvars: %w", err)
	}

	targets := make([]string, len(found))
	for i, s := range found {
		targets[i] = s.TerraformTarget()
	}
	return targets, found, nil
}

// bootstrapAttackerIAMUser performs the one-time bootstrap of the attacker IAM admin user.
// It uses the setup profile to deploy the attacker environment module, extracts the
// generated IAM credentials, and stores them in the config for future use.
func bootstrapAttackerIAMUser(runner *terraform.Runner, cfg *config.Config) error {
	// Ensure terraform is initialized before bootstrap
	if !runner.IsInitialized() {
		if err := runner.Init(); err != nil {
			return fmt.Errorf("terraform init failed: %w", err)
		}
	}

	// Apply only the attacker environment module
	if err := runner.ApplyTarget("module.attacker_environment", true); err != nil {
		return fmt.Errorf("failed to apply attacker environment: %w", err)
	}

	// Extract credentials from terraform output
	outputJSON, err := runner.OutputJSON()
	if err != nil {
		return fmt.Errorf("failed to read terraform outputs: %w", err)
	}

	var outputs map[string]struct {
		Value     interface{} `json:"value"`
		Sensitive bool        `json:"sensitive"`
	}
	if err := json.Unmarshal([]byte(outputJSON), &outputs); err != nil {
		return fmt.Errorf("failed to parse terraform outputs: %w", err)
	}

	accessKeyOutput, ok := outputs["attacker_admin_user_access_key_id"]
	if !ok {
		return fmt.Errorf("attacker_admin_user_access_key_id output not found")
	}
	secretKeyOutput, ok := outputs["attacker_admin_user_secret_access_key"]
	if !ok {
		return fmt.Errorf("attacker_admin_user_secret_access_key output not found")
	}

	accessKeyID, ok := accessKeyOutput.Value.(string)
	if !ok || accessKeyID == "" {
		return fmt.Errorf("attacker_admin_user_access_key_id output is empty or not a string")
	}
	secretKey, ok := secretKeyOutput.Value.(string)
	if !ok || secretKey == "" {
		return fmt.Errorf("attacker_admin_user_secret_access_key output is empty or not a string")
	}

	// Store credentials in config
	cfg.AWS.Attacker.IAMAccessKeyID = accessKeyID
	cfg.AWS.Attacker.IAMSecretKey = secretKey

	// Save updated config
	if err := cfg.Save(); err != nil {
		return fmt.Errorf("failed to save config with attacker credentials: %w", err)
	}

	return nil
}
