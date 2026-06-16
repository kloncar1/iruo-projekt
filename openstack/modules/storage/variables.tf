# =============================================================================
# modules/storage/variables.tf — Swift (objektna) + Manila (datotečna) pohrana
# =============================================================================
variable "name_prefix" {
  description = "Prefiks naziva."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR programerske mreže (least-privilege pristup file shareu)."
  type        = string
}

variable "container_name" {
  description = "Naziv Swift containera (objektna pohrana za Moodle datoteke)."
  type        = string
  default     = "moodledata"
}

variable "share_name" {
  description = "Naziv Manila sharea (datotečna pohrana za backupe)."
  type        = string
  default     = "backups"
}

variable "share_size" {
  description = "Veličina file sharea u GB."
  type        = number
  default     = 50
}

variable "metadata" {
  description = "Metadata (tagovi project/environment)."
  type        = map(string)
}
