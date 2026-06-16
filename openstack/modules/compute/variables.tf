# =============================================================================
# modules/compute/variables.tf — Nova instance (jump | lead | moodle)
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva, npr. techsprint-testing-dev-luka-moodle."
  type        = string
}

variable "role" {
  description = "Logička uloga: jump | lead | moodle."
  type        = string
}

variable "image_id" {
  description = "ID OS slike (Rocky Linux 9)."
  type        = string
}

variable "flavor_id" {
  description = "ID flavora (2 vCPU / 4 GB)."
  type        = string
}

variable "key_pair_name" {
  description = "Naziv SSH ključa (keypair)."
  type        = string
}

variable "network_ids" {
  description = "Lista ID-eva mreža na koje se spaja instanca (npr. [dev_net, mgmt_net])."
  type        = list(string)
}

variable "security_group_names" {
  description = "Lista naziva security grupa."
  type        = list(string)
}

variable "instance_count" {
  description = "Broj instanci (Moodle = 2 radi HA)."
  type        = number
  default     = 1
}

variable "root_volume_size" {
  description = "Veličina boot (OS) volumena u GB."
  type        = number
  default     = 20
}

variable "data_volume_size" {
  description = "Veličina data volumena u GB (uz OS volumen = 2 diska po instanci)."
  type        = number
  default     = 20
}

variable "create_floating_ip" {
  description = "Dodijeli floating IP (samo jump host = jedini javni pristup)."
  type        = bool
  default     = false
}

variable "external_network_name" {
  description = "Naziv vanjske mreže (pool za floating IP)."
  type        = string
  default     = "public"
}

variable "metadata" {
  description = "Metadata mapa (tagovi project/environment)."
  type        = map(string)
}

variable "install_moodle" {
  description = "Instaliraj i konfiguriraj Moodle (web, MariaDB, CLI instalacija)."
  type        = bool
  default     = false
}

variable "moodle_version_url" {
  description = "URL Moodle arhive (LTS verzija)."
  type        = string
  default     = "https://download.moodle.org/download.php/direct/stable405/moodle-latest-405.tgz"
}
