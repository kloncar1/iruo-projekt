#!/usr/bin/env bash
# =============================================================================
# deploy.sh — JEDINSTVENA ulazna skripta projekta.
# Zadatak: "Skripta mora primati putanju do .csv datoteke kako bi automatski
# kreirala infrastrukturu za varijabilni broj korisnika. Skripta se pokreće
# jednom, ne pokreće se više skripti."
#
#   Primjeri:
#     ./deploy.sh --csv data/users.csv --cloud all       --action test
#     ./deploy.sh --csv data/users.csv --cloud azure     --action validate
#     ./deploy.sh --csv data/users.csv --cloud openstack --action plan
#
# Bez kredencijala oblaka koristi se --action test|validate.
# --action plan|apply zahtijeva stvarne kredencijale (vidi README.md).
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"

CSV="data/users.csv"
CLOUD="all"
ACTION="test"

usage() { sed -n '3,16p' "$0"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --csv)    CSV="$2";    shift 2;;
    --cloud)  CLOUD="$2";  shift 2;;
    --action) ACTION="$2"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "Nepoznat argument: $1" >&2; usage; exit 1;;
  esac
done

[[ -f "$CSV" ]] || { echo "Greška: CSV ne postoji: $CSV" >&2; exit 1; }
CSV_ABS="$(realpath "$CSV")"

case "$CLOUD" in
  azure)     ROOTS=(azure);;
  openstack) ROOTS=(openstack);;
  all)       ROOTS=(azure openstack);;
  *) echo "Greška: --cloud mora biti azure|openstack|all" >&2; exit 1;;
esac

echo "### IRUO deploy | CSV=$CSV_ABS | cloud=$CLOUD | action=$ACTION"

# --- Sloj A: provjeri logiku CSV-a PRIJE Terraforma (ne treba oblak ni TF) ---
echo "--- [A] Provjera CSV logike ---"
bash scripts/verify_csv_logic.sh "$CSV"

# --- Terraform po okolinama ---
for r in "${ROOTS[@]}"; do
  echo "=================  $r  ================="
  terraform -chdir="$r" init -backend=false -input=false >/dev/null
  case "$ACTION" in
    validate) terraform -chdir="$r" validate;;
    test)     terraform -chdir="$r" test  -var="users_csv=$CSV_ABS";;
    plan)     terraform -chdir="$r" plan  -var="users_csv=$CSV_ABS";;
    apply)    terraform -chdir="$r" apply -var="users_csv=$CSV_ABS" -auto-approve;;
    *) echo "Greška: --action mora biti validate|test|plan|apply" >&2; exit 1;;
  esac
done
echo "### Gotovo."
