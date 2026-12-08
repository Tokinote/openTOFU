variable "node" {
  type = string
}

variable "name" {
  description = "Nazwa kontenera = nazwa katalogu z danymi w /tank/appdata"
  type        = string
}

variable "vm_id" {
  type = number
}

variable "image" {
  description = "Obraz OCI z konkretnym tagiem, nie latest"
  type        = string
}

variable "ip" {
  description = "np. 10.0.0.200/24"
  type        = string
}

variable "gateway" {
  type = string
}

variable "mounts" {
  description = "podkatalog w /tank/appdata/<name> => sciezka w kontenerze"
  type        = map(string)
  default     = {}
}

variable "env" {
  description = "Zmienne srodowiskowe aplikacji"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 2048
}

variable "disk_size" {
  description = "GB, musi pomiescic rozpakowany obraz"
  type        = number
  default     = 8
}
