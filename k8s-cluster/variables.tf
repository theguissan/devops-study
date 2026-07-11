variable "nodes" {
  description = "Definição das VMs do cluster kubernetes"
  type = map(object({
    cpus = number
    memory = string
    disk = string
  }))
  default = {
    "control-plane" = {cpus = 2, memory = "2G", disk = "10G"}
    "node1" = {cpus = 2, memory = "2G", disk = "5G"}
    "node2" = {cpus = 2, memory = "2G", disk = "5G"}
  }
}

variable "ssh_public_key_path" {
    description = "Caminho para a chave pública SSH usada para acessar as VMs (injetada via cloud-init)"
    type        = string
    default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_private_key_path" {
    description = "Caminho para a chave privada SSH corresponde (usada pelo Ansible para autenticar)"
    type        = string
    default     = "~/.ssh/id_rsa"
}