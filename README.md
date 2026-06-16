# IRUO — TechSprint: automatizirana izolirana okolina za Moodle

Infrastruktura u obliku koda (Terraform) koja iz jedne CSV datoteke gradi izoliranu testnu
okolinu za **Moodle**, u dvije platforme — **Microsoft Azure** i **OpenStack**. Svaki programer
dobiva vlastitu, sigurnu i neovisnu infrastrukturu, a voditelj tima nadzor nad svima.

Ispravnost konfiguracije provjerava se automatiziranim testovima (`terraform test`), validacijom,
linterom i sigurnosnim skeniranjem.

## Struktura

```
.
├─ data/users.csv         # ulaz: ime;prezime;rola (1 voditelj + 2 programera)
├─ deploy.sh              # jedna ulazna skripta (prima --csv, pokreće se jednom)
├─ Makefile               # fmt / validate / lint / test / scan / cost / verify
├─ azure/                 # Azure okolina: network, compute, storage, loadbalancer, identity
├─ openstack/             # OpenStack okolina: identity, network, compute, storage, loadbalancer
└─ scripts/               # verify_csv_logic, verify_least_privilege
```

Svaka okolina ima `modules/` (ponovno iskoristivi moduli) i `tests/` (jedinični testovi).

## Brzi start

Preduvjeti: `terraform`, `tflint`, `trivy`, `infracost` (instalirati prema potrebi).

```bash
make help        # popis ciljeva
make verify      # sve provjere (fmt, validate, lint, test, scan)
```

## Testiranje

| Vrsta | Naredba | Provjerava |
|-------|---------|------------|
| Statička analiza | `make scan`, `make csv-check`, `make rbac-check` | sigurnost, ispravnost ulaza, least-privilege |
| Terraform | `make validate`, `make lint`, `make test` | sintaksa, best-practice i asercije nad konfiguracijom |
| Trošak | `make cost` | procjena mjesečnog troška (Azure) |

Trenutno stanje: Azure `terraform test` 5/5, OpenStack 4/4, `tflint` bez grešaka, `trivy` bez
sigurnosnih nalaza.

## Pokretanje

```bash
./deploy.sh --csv data/users.csv --cloud all --action test      # automatizirani testovi
./deploy.sh --csv data/users.csv --cloud azure --action plan    # zahtijeva kredencijale
```

Stvarni `plan`/`apply` zahtijeva pristupne podatke oblaka (Azure pretplata, OpenStack `clouds.yaml`).
