# =============================================================================
# modules/compute/variables.tf — parametrizirani skup VM-ova (jump | lead | moodle)
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva resursa, npr. techsprint-testing-dev-luka-moodle."
  type        = string
}

variable "role" {
  description = "Logička uloga skupa VM-ova: jump | lead | moodle."
  type        = string
}

variable "location" {
  description = "Azure regija."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group u koji se postavljaju VM-ovi."
  type        = string
}

variable "subnet_id" {
  description = "ID subneta na koji se spajaju mrežne kartice."
  type        = string
}

variable "vm_size" {
  description = "Veličina VM-a (2 vCPU / 4 GB)."
  type        = string
}

variable "admin_username" {
  description = "Administratorski korisnik na VM-u."
  type        = string
}

variable "ssh_public_key" {
  description = "Javni SSH ključ (OpenSSH format) za prijavu."
  type        = string
}

variable "instance_count" {
  description = "Broj VM-ova u skupu (Moodle = 2 radi visoke dostupnosti)."
  type        = number
  default     = 1
}

variable "create_public_ip" {
  description = "Stvori javni IP (samo za jump host; jedini javni IP u okolini)."
  type        = bool
  default     = false
}

variable "enable_ip_forwarding" {
  description = "Uključi IP forwarding na NIC-u (jump host kao egress NAT)."
  type        = bool
  default     = false
}

variable "static_private_ip" {
  description = "Statički privatni IP (npr. za jump host). null = dinamički."
  type        = string
  default     = null
}

variable "application_security_group_ids" {
  description = "Lista ASG-ova na koje se vežu NIC-evi (Moodle instance)."
  type        = list(string)
  default     = []
}

variable "identity_ids" {
  description = "User-Assigned Managed Identity ID-evi za pristup pohrani (least-privilege, bez tajni)."
  type        = list(string)
  default     = []
}

variable "mount_storage" {
  description = "Montiraj objektnu (Blob) i datotečnu (Files) pohranu putem cloud-inita."
  type        = bool
  default     = false
}

variable "install_moodle" {
  description = "Instaliraj i konfiguriraj Moodle (web, MariaDB, CLI instalacija) putem cloud-inita."
  type        = bool
  default     = false
}

variable "moodle_version_url" {
  description = "URL Moodle arhive (LTS verzija)."
  type        = string
  default     = "https://download.moodle.org/download.php/direct/stable405/moodle-latest-405.tgz"
}

variable "blob_account" {
  description = "Naziv storage accounta za montiranje (Blob/Files)."
  type        = string
  default     = ""
}

variable "blob_container" {
  description = "Naziv blob containera (objektna pohrana)."
  type        = string
  default     = ""
}

variable "file_share" {
  description = "Naziv file sharea (datotečna pohrana)."
  type        = string
  default     = ""
}

variable "data_disk_size_gb" {
  description = "Veličina data diska u GB (uz OS disk = 2 managed diska po instanci)."
  type        = number
  default     = 32
}

variable "disk_type" {
  description = "Tip managed diska (npr. StandardSSD_LRS, Premium_LRS)."
  type        = string
  default     = "StandardSSD_LRS"
}

variable "data_mount" {
  description = "Točka montiranja data diska unutar VM-a."
  type        = string
  default     = "/opt/moodledata"
}

variable "image_publisher" {
  description = "Marketplace publisher OS slike (Rocky Linux 9)."
  type        = string
  default     = "resf"
}

variable "image_offer" {
  description = "Marketplace offer OS slike."
  type        = string
  default     = "rockylinux-x86_64"
}

variable "image_sku" {
  description = "Marketplace SKU OS slike."
  type        = string
  default     = "9-base"
}

variable "image_version" {
  description = "Verzija OS slike."
  type        = string
  default     = "latest"
}

variable "tags" {
  description = "Zajednički tagovi resursa."
  type        = map(string)
}
