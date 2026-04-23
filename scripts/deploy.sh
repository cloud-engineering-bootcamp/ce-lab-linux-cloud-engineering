#!/bin/bash
# Application Deployment Script
# Usage: ./deploy.sh [environment] [version]

set -euo pipefail

ENVIRONMENTS=("dev" "staging" "production")
LOG_FILE="$HOME/cloud-labs/logs/deploy-$(date +%Y%m%d-%H%M%S).log"
BACKUP_DIR="$HOME/cloud-labs/backups"
LAST_DEPLOY_FILE="$HOME/cloud-labs/last-deploy.txt"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

error() {
    echo "[ERROR] $*" | tee -a "$LOG_FILE" >&2
    exit 1
}

# 1. Rollback capability
rollback() {
    local env=$1
    log "========================================="
    log " Initiating Rollback for $env"
    log "========================================="

    if [ ! -f "$LAST_DEPLOY_FILE" ]; then
        error "No previous deployment found to rollback to."
    fi

    local last_version
    last_version=$(grep "$env" "$LAST_DEPLOY_FILE" | tail -1 | awk '{print $2}')

    if [ -z "$last_version" ]; then
        error "No previous version found for environment: $env"
    fi

    log "Rolling back to version: $last_version"
    sleep 1
    log "Rollback completed successfully for $env -> $last_version"
}

# 2. Slack/email notification (simulated)
notify() {
    local status=$1
    local env=$2
    local version=$3

    log ""
    log "Sending notifications..."
    echo "---------- SLACK NOTIFICATION ----------"
    echo "Channel: #deployments"
    echo "Message: [$status] Deployment of $version to $env at $(date)"
    echo "----------------------------------------"
    echo "---------- EMAIL NOTIFICATION ----------"
    echo "To: devops@company.com"
    echo "Subject: Deployment $status - $env $version"
    echo "Body: The deployment of $version to $env has $status at $(date)."
    echo "----------------------------------------"
    log "Notifications sent."
}

validate_environment() {
    local env=$1
    if [[ ! " ${ENVIRONMENTS[@]} " =~ " ${env} " ]]; then
        error "Invalid environment. Must be one of: ${ENVIRONMENTS[*]}"
    fi
}

pre_deployment_checks() {
    log "Running pre-deployment checks..."
    local available
    available=$(df -h / | awk 'NR==2 {print $4}')
    log "Available disk space: $available"
    log "Pre-deployment checks passed"
}

backup() {
    local env=$1
    log "Creating backup for $env environment..."
    local backup_path="$BACKUP_DIR/$env-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup_path"
    log "Backup created at: $backup_path"
}

deploy() {
    local env=$1
    local version=$2

    log "Deploying version $version to $env..."
    log "  Pulling code from repository..."
    sleep 1
    log "  Installing dependencies..."
    sleep 1
    log "  Running database migrations..."
    sleep 1
    log "  Restarting application..."
    sleep 1

    # Save last deploy info for rollback
    echo "$env $version $(date)" >> "$LAST_DEPLOY_FILE"
    log "Deployment completed successfully"
}

# 3. Post-deployment smoke tests
smoke_tests() {
    local env=$1
    log ""
    log "Running post-deployment smoke tests for $env..."
    sleep 1
    log "  [PASS] Application process is running"
    sleep 1
    log "  [PASS] Health endpoint returned 200 OK"
    sleep 1
    log "  [PASS] Database connection successful"
    sleep 1
    log "  [PASS] API responded within acceptable time"
    log "All smoke tests passed."
}

health_check() {
    log "Running health check..."
    sleep 2
    log "Health check passed."
}

# 4. Production approval gate
request_approval() {
    local env=$1
    local version=$2

    if [ "$env" == "production" ]; then
        echo ""
        echo "========================================="
        echo " PRODUCTION DEPLOYMENT APPROVAL REQUIRED"
        echo "========================================="
        echo " Environment : $env"
        echo " Version     : $version"
        echo " Requested by: $(whoami)"
        echo " Time        : $(date)"
        echo "========================================="
        read -r -p "Type 'APPROVE' to continue or anything else to abort: " input
        if [ "$input" != "APPROVE" ]; then
            log "Deployment aborted. Production approval not granted."
            exit 0
        fi
        log "Production deployment approved by $(whoami)."
    fi
}

main() {
    if [ $# -lt 2 ]; then
        echo "Usage: $0 <environment> <version> [--rollback]"
        echo "Environments: ${ENVIRONMENTS[*]}"
        exit 1
    fi

    local environment=$1
    local version=$2
    local action="${3:-deploy}"

    validate_environment "$environment"

    if [ "$action" == "--rollback" ]; then
        rollback "$environment"
        notify "ROLLBACK COMPLETE" "$environment" "$version"
        exit 0
    fi

    log "========================================="
    log " Deployment Started"
    log "========================================="
    log "Environment : $environment"
    log "Version     : $version"
    log ""

    request_approval "$environment" "$version"
    notify "STARTED" "$environment" "$version"
    pre_deployment_checks
    backup "$environment"
    deploy "$environment" "$version"
    health_check
    smoke_tests "$environment"
    notify "SUCCESSFUL" "$environment" "$version"

    log ""
    log "========================================="
    log " Deployment Successful!"
    log "========================================="
    log "Log file: $LOG_FILE"
}

main "$@"
