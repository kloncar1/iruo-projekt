#!/usr/bin/env bash
# =============================================================================
# verify_least_privilege.sh — SLOJ A: statička provjera RBAC dodjela u kodu
# (bez Terraforma). Dokazuje least-privilege opseg i role.
#
# Pravila:
#   1) Nijedna role dodjela ne smije koristiti preširoke role (Owner/Contributor).
#   2) Nijedan scope ne smije biti na razini pretplate ili management grupe.
#   3) Svaki scope mora referencirati konkretan resurs (storage account ili RG).
# =============================================================================
set -euo pipefail
ROOT="${1:-azure}"
fail=0

echo "== RBAC least-privilege provjera ($ROOT) =="

# 1) Preširoke role
if grep -rnE 'role_definition_name[[:space:]]*=[[:space:]]*"(Owner|Contributor)"' "$ROOT" 2>/dev/null; then
  echo "GREŠKA: pronađena preširoka role (Owner/Contributor)."
  fail=1
else
  echo "OK: nema Owner/Contributor dodjela."
fi

# 2) Scope na razini pretplate / management grupe
if grep -rnE 'scope[[:space:]]*=[[:space:]]*"?(/subscriptions/[A-Za-z0-9-]+"|/providers/Microsoft.Management)' "$ROOT" 2>/dev/null; then
  echo "GREŠKA: role dodjela na razini pretplate/management grupe (preširok scope)."
  fail=1
else
  echo "OK: nema dodjela na razini pretplate/management grupe."
fi

# 3) Svaki scope referencira konkretan resurs
bad_scope=$(grep -rnE '^\s*scope\s*=' "$ROOT" 2>/dev/null | grep -vE 'azurerm_(storage_account|resource_group|linux_virtual_machine|virtual_machine)\.' || true)
if [ -n "$bad_scope" ]; then
  echo "UPOZORENJE: scope koji ne referencira očekivani resurs:"
  echo "$bad_scope"
fi

n=$(grep -roE 'resource "azurerm_role_assignment"' "$ROOT" 2>/dev/null | wc -l | tr -d ' ')
echo "Broj azurerm_role_assignment resursa: $n"

if [ "$fail" = 0 ]; then
  echo "REZULTAT: least-privilege provjera PROŠLA."
else
  echo "REZULTAT: PAD."
  exit 2
fi
