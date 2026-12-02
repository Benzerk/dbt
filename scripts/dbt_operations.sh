#!/bin/bash
#
# dbt_operations.sh - Shared dbt command execution and logging for activate.sh and make.sh.
#
# Usage:
#   source scripts/dbt_operations.sh
#   run_dbt_operation "<description>" dbt <command> [arguments...]
#
# Must be sourced; local_logs_dir must point to an existing, writable log directory.
# Returns the dbt or tee failure status; callers handle interruption, prompts and exit.
#

run_dbt_operation() {
    local description="$1"
    local timestamp
    timestamp=$(date +"%Y%m%d%H%M%S")
    local dbt_command="$3"
    local logs_filepath="${local_logs_dir%/}/dbt_${dbt_command}_output_${timestamp}.log"
    local -a operation_status
    shift 1
    
    echo "Starting action: ${description}"
    echo "Running dbt command: $*"
    "$@" 2>&1 | tee "$logs_filepath"
    operation_status=("${PIPESTATUS[@]}")
    if [[ ${operation_status[0]} -ne 0 ]]; then
        echo "Detected errors. Please check file ${logs_filepath} for details." >&2
        return "${operation_status[0]}"
    fi
    if [[ ${operation_status[1]} -ne 0 ]]; then
        echo "Error: Unable to write log file ${logs_filepath}." >&2
        return "${operation_status[1]}"
    fi
}
