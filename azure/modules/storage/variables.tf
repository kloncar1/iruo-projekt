# =============================================================================
# modules/storage/variables.tf — objektna (Blob) i datotečna (Files) pohrana
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva resursa, npr. techsprint-testing-dev-luka."
  type        = string
}

variable "short" {
  description = "Kratko ime korisnika (za globalno jedinstven naziv storage accounta)."
  type        = string
}

variable "location" {
  description = "Azure regija."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group programera."
  type        = string
}

variable "account_tier" {
  description = "Razina storage accounta."
  type        = string
  default     = "Standard"
}

variable "replication_type" {
  description = "Tip replikacije (LRS za testnu okolinu)."
  type        = string
  default     = "LRS"
}

variable "container_name" {
  description = "Naziv blob containera za Moodle datoteke (objektna pohrana)."
  type        = string
  default     = "moodledata"
}

variable "file_share_name" {
  description = "Naziv file sharea za sigurnosne kopije (datotečna pohrana)."
  type        = string
  default     = "backups"
}

variable "file_share_quota_gb" {
  description = "Kvota file sharea u GB."
  type        = number
  default     = 50
}

variable "tags" {
  description = "Zajednički tagovi."
  type        = map(string)
}
