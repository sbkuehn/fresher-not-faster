#!/usr/bin/env bash
# ============================================================
# azure_cost.sh
# Month-to-date Azure cost by service via the Azure CLI.
#
# Project : Fresher Is Not Faster (companion code)
# Author  : Shannon Eldridge-Kuehn
# Created : 2026-06-26
# Version : 1.0.0
# License : MIT
# ============================================================
#
# USAGE
#   export AZURE_SUBSCRIPTION_ID=00000000-0000-0000-0000-000000000000
#   ./azure_cost.sh
#   # or pass the subscription id as the first argument:
#   ./azure_cost.sh <sub-id>
#
# REQUIRES
#   Azure CLI (az login). No extension needed: Microsoft removed
#   "az costmanagement query", so this calls the Query API directly.
# ============================================================
set -euo pipefail

SUB="${1:-${AZURE_SUBSCRIPTION_ID:-}}"
if [[ -z "${SUB}" ]]; then
  echo "Set AZURE_SUBSCRIPTION_ID or pass a subscription id as the first argument." >&2
  exit 1
fi

az rest --method post \
  --url "https://management.azure.com/subscriptions/${SUB}/providers/Microsoft.CostManagement/query?api-version=2023-11-01" \
  --body '{
    "type": "ActualCost",
    "timeframe": "MonthToDate",
    "dataset": {
      "granularity": "Daily",
      "aggregation": {"totalCost": {"name": "Cost", "function": "Sum"}},
      "grouping": [{"type": "Dimension", "name": "ServiceName"}]
    }
  }'
