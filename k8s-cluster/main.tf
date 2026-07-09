terraform {
    required_providers {
        multipass = {
            source = "todoroff/multipass"
            version = "~> 1.5"
        }
        local = {
            source = "hashicorp/local"
            version = "~> 2.5"
    }
    }
}

provider "multipass" {
    command_timeout = 600
}


# cria VMs e utiliza recurso de cloud init para importar a chave ssh do host para as VMs

resource "multipass_instance" "this" {

    for_each = var.nodes

    name = each.key
    cpus = each.value.cpus
    memory = each.value.memory
    disk = each.value.disk
    image = "jammy"


    cloud_init = templatefile("${path.module}/templates/cloud-init.tpl", {
        ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
    })
}


# cria o arquivo de inventório do ansible de acordo com o template inventory.tpl

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tpl", {
    control_plane_ip = multipass_instance.this["control-plane"].ipv4[0]
    workers = {
      for k, v in multipass_instance.this : k => v.ipv4[0]
      if k != "control-plane"
    }
    ssh_private_key_path = var.ssh_private_key_path
  })
  filename = "${path.module}/ansible/inventory.ini"
}

resource "null_resource" "wait_for_ssh" {
  depends_on = [multipass_instance.this]

  provisioner "local-exec" {
    command = "sleep 90"
  }
}

resource "null_resource" "run_ansible" {
  depends_on = [local_file.ansible_inventory, null_resource.wait_for_ssh]

  triggers = {
    inventory_hash = local_file.ansible_inventory.content
  }

  provisioner "local-exec" {
    command     = "ansible-playbook -i inventory.ini playbook.yml"
    working_dir = "${path.module}/ansible"
  }
}

output "ips" {
  description = "IPs das VMs criadas"
  value = {for k, v in multipass_instance.this : k => v.ipv4[0]}
}