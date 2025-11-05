# Makefile for yyan.io infrastructure and operations
# All commands automatically display GCP trial countdown

.PHONY: help _show_trial

# Color codes for output
COLOR_RESET := \033[0m
COLOR_CYAN := \033[36m
COLOR_GREEN := \033[32m
COLOR_YELLOW := \033[33m

# Default target
.DEFAULT_GOAL := help

# Helper to show trial countdown (fast, local only - no API calls)
_show_trial:
	@echo ""
	@echo "$(COLOR_CYAN)GCP Project Free Trial$(COLOR_RESET)"
	@cd infra/utils && python trial_countdown.py
	@echo ""

# Help command (with trial info)
help: _show_trial ## Show available make commands
	@echo "$(COLOR_CYAN)Available Commands:$(COLOR_RESET)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | grep -v "^_" | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(COLOR_GREEN)%-20s$(COLOR_RESET) %s\n", $$1, $$2}'
	@echo ""

# ============================================================================
# Infrastructure Commands (Main)
# ============================================================================

infra_on: _show_trial ## 🚀 One-command deploy ALL infrastructure (GCP + AWS)
	@echo "$(COLOR_CYAN)╔════════════════════════════════════════════════════════╗$(COLOR_RESET)"
	@echo "$(COLOR_CYAN)║  Deploying ALL Infrastructure (GCP + AWS)             ║$(COLOR_RESET)"
	@echo "$(COLOR_CYAN)╚════════════════════════════════════════════════════════╝$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Step 1/2: Deploying GCP infrastructure...$(COLOR_RESET)"
	@cd infra/gcp && terraform init -upgrade && terraform apply -auto-approve
	@echo "$(COLOR_GREEN)✓ GCP infrastructure deployed!$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Step 2/2: Deploying AWS DNS...$(COLOR_RESET)"
	@LB_IP=$$(cd infra/gcp && terraform output -raw load_balancer_ip) && \
	cd infra/aws && terraform init -upgrade && terraform apply -auto-approve -var="load_balancer_ip=$$LB_IP"
	@echo "$(COLOR_GREEN)✓ AWS DNS deployed!$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_GREEN)╔════════════════════════════════════════════════════════╗$(COLOR_RESET)"
	@echo "$(COLOR_GREEN)║  ✓ ALL Infrastructure Successfully Deployed!          ║$(COLOR_RESET)"
	@echo "$(COLOR_GREEN)╚════════════════════════════════════════════════════════╝$(COLOR_RESET)"
	@echo ""
	@cd infra/gcp && terraform output -raw deployment_summary
	@cd infra/aws && terraform output -raw deployment_summary

infra_off: _show_trial ## 💥 One-command destroy ALL infrastructure (AWS + GCP)
	@echo "$(COLOR_YELLOW)╔════════════════════════════════════════════════════════╗$(COLOR_RESET)"
	@echo "$(COLOR_YELLOW)║  WARNING: Destroying ALL Infrastructure!              ║$(COLOR_RESET)"
	@echo "$(COLOR_YELLOW)╚════════════════════════════════════════════════════════╝$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Step 1/2: Destroying AWS DNS (must go first)...$(COLOR_RESET)"
	@cd infra/aws && terraform init -upgrade && terraform destroy -auto-approve -var="load_balancer_ip=0.0.0.0" || true
	@echo "$(COLOR_GREEN)✓ AWS DNS destroyed!$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_CYAN)Step 2/2: Destroying GCP infrastructure...$(COLOR_RESET)"
	@cd infra/gcp && terraform init -upgrade && terraform destroy -auto-approve
	@echo "$(COLOR_GREEN)✓ GCP infrastructure destroyed!$(COLOR_RESET)"
	@echo ""
	@echo "$(COLOR_GREEN)╔════════════════════════════════════════════════════════╗$(COLOR_RESET)"
	@echo "$(COLOR_GREEN)║  ✓ ALL Infrastructure Successfully Destroyed!         ║$(COLOR_RESET)"
	@echo "$(COLOR_GREEN)╚════════════════════════════════════════════════════════╝$(COLOR_RESET)"

status: _show_trial ## 📊 Show deployment status
	@echo "$(COLOR_CYAN)Deployment Status$(COLOR_RESET)"
	@echo ""
	@cd infra/gcp && terraform output -raw deployment_summary 2>/dev/null || echo "Run 'make infra_on' first"
	@cd infra/aws && terraform output -raw deployment_summary 2>/dev/null || echo "Run 'make infra_on' first"

