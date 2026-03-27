#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
# deploy.sh — One-command environment deployment
# Usage:
#   ./scripts/deploy.sh dev
#   ./scripts/deploy.sh staging
#   ./scripts/deploy.sh prod
#
# What it does:
#   1. Validates the environment argument
#   2. Runs tfsec + Checkov security scans locally
#   3. Runs terraform init + plan
#   4. Asks for confirmation before applying (skipped with --auto-approve)
#   5. Applies the plan
#   6. Outputs all resource ARNs for the CI/CD pipeline
# ═══════════════════════════════════════════════════════════════════
set -euo pipefail

# ── Colours ──────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
log_info()    { echo -e "${CYAN}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}   $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# ── Args ──────────────────────────────────────────────────────────
ENV="${1:-}"
AUTO_APPROVE="${2:-}"

if [[ -z "$ENV" ]]; then
  echo "Usage: $0 <environment> [--auto-approve]"
  echo "       Environments: dev | staging | prod"
  exit 1
fi

if [[ ! "$ENV" =~ ^(dev|staging|prod)$ ]]; then
  log_error "Invalid environment: '$ENV'. Must be dev, staging, or prod."
fi

ENV_DIR="environments/${ENV}"
TFVARS="${ENV}.tfvars"

if [[ ! -d "$ENV_DIR" ]]; then
  log_error "Environment directory not found: $ENV_DIR"
fi

echo ""
echo "════════════════════════════════════════════════════════════"
echo "  ShopStream Infrastructure Deploy"
echo "  Environment : $ENV"
echo "  Directory   : $ENV_DIR"
echo "════════════════════════════════════════════════════════════"
echo ""

# ── Pre-flight: check tools ───────────────────────────────────────
for tool in terraform tfsec checkov; do
  if ! command -v $tool &>/dev/null; then
    log_warn "$tool not found. Skipping $tool scan."
  fi
done

# ── Security scans ────────────────────────────────────────────────
log_info "Running tfsec security scan..."
if command -v tfsec &>/dev/null; then
  tfsec "$ENV_DIR" --no-color && log_success "tfsec passed"
else
  log_warn "tfsec not installed — skipping"
fi

log_info "Running Checkov policy-as-code scan..."
if command -v checkov &>/dev/null; then
  checkov -d "$ENV_DIR" --framework terraform --quiet \
    && log_success "Checkov passed — zero HIGH findings"
else
  log_warn "Checkov not installed — skipping"
fi

# ── Terraform init + plan ─────────────────────────────────────────
log_info "Running terraform init..."
terraform -chdir="$ENV_DIR" init -input=false -no-color
log_success "Terraform init complete"

log_info "Running terraform plan..."
terraform -chdir="$ENV_DIR" plan \
  -var-file="$TFVARS" \
  -input=false \
  -no-color \
  -out=tfplan.binary

# ── Confirmation ──────────────────────────────────────────────────
if [[ "$AUTO_APPROVE" != "--auto-approve" ]]; then
  echo ""
  log_warn "Review the plan above. Type 'yes' to apply to $ENV:"
  read -r CONFIRM
  if [[ "$CONFIRM" != "yes" ]]; then
    log_error "Aborted by user."
  fi
fi

# ── Apply ─────────────────────────────────────────────────────────
log_info "Applying Terraform plan to $ENV..."
terraform -chdir="$ENV_DIR" apply tfplan.binary -no-color
log_success "Deployment to $ENV complete!"

# ── Print outputs ─────────────────────────────────────────────────
echo ""
log_info "Infrastructure outputs (copy these into your CI/CD secrets):"
echo "─────────────────────────────────────────────────────────────"
terraform -chdir="$ENV_DIR" output -no-color 2>/dev/null || true
echo "─────────────────────────────────────────────────────────────"
echo ""
log_success "Done. ShopStream $ENV is ready."
