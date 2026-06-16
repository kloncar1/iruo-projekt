#!/usr/bin/env bash
# =============================================================================
# verify_csv_logic.sh — SLOJ A test: dokazuje logiku CSV -> resursi BEZ Terraforma
# Validira ulaz i ispisuje očekivani broj resursa po okolini.
# Vraća izlazni kod != 0 ako CSV nije ispravan (koristi se i u CI/dokumentaciji).
#
# Format CSV-a:  ime;prezime;rola   (rola = developer | devops_lead)
# Pravilo zadatka: minimalno 2 programera i točno 1 voditelj.
# =============================================================================
set -euo pipefail
CSV="${1:-data/users.csv}"
[[ -f "$CSV" ]] || { echo "Greška: nema CSV: $CSV" >&2; exit 1; }

awk -F';' '
NR==1 { next }                                   # preskoči zaglavlje
{ gsub(/\r/,"") }                                # ukloni CR (WSL/CRLF)
/^[[:space:]]*$/ { next }                         # preskoči prazne retke
{
  ime=$1; prezime=$2; rola=$3
  if (ime=="" || prezime=="" || rola=="") { print "GREŠKA: nepotpun red: " $0 > "/dev/stderr"; err=1; next }
  key=ime "." prezime
  if (seen[key]++) { print "GREŠKA: duplikat korisnika: " key > "/dev/stderr"; err=1 }
  if      (rola=="developer")   dev++
  else if (rola=="devops_lead") lead++
  else { print "GREŠKA: nepoznata rola \"" rola "\" (dozvoljeno: developer|devops_lead)" > "/dev/stderr"; err=1 }
  total++
}
END {
  if (lead+0 != 1) { print "GREŠKA: očekujem točno 1 devops_lead, imam " lead+0 > "/dev/stderr"; err=1 }
  if (dev+0  < 2)  { print "GREŠKA: očekujem >=2 developera, imam "   dev+0  > "/dev/stderr"; err=1 }

  printf "Korisnika ukupno:                 %d\n", total+0
  printf "  developera:                     %d\n", dev+0
  printf "  devops_lead:                    %d\n", lead+0
  print  "Očekivani resursi po okolini (Azure/OpenStack):"
  printf "  izolirana mreža (1 po programeru):           %d\n", dev+0
  printf "  Moodle VM (2 po programeru, HA iza LB-a):    %d\n", dev*2
  printf "  Load balancer (1 po programeru):             %d\n", dev+0
  printf "  managed diskovi (OS+data, 2 po VM-u):        %d\n", dev*2*2
  printf "  Jump host / bastion (1 javni, zajednički):   1\n"
  printf "  Voditeljev (lead) VM (1):                    1\n"
  printf "  resource grupa / projekt (1 po korisniku):   %d\n", total+0

  if (err) { print "REZULTAT: CSV NIJE ISPRAVAN."; exit 2 }
  print "REZULTAT: CSV logika VALJANA."
}
' "$CSV"
