terraform {
    required_providers {
        multipass = {
            source = "todoroff/multipass"
            version = "~> 1.5"
        }
    }
}

provider "multipass" {
    command_timeout = 600
}


resource "multipass_instance" "k8s_master" {

    name = "control-plane"
    cpus = 2
    memory = "2G"
    disk = "10G"
    image = "jammy"
}

resource "multipass_instance" "k8s_worker" {

    count = 2
    name = "k8s-worker-${count.index + 1}"
    cpus = 1
    memory = "1G"
    disk = "5G"
    image = "jammy"


    depends_on = [ multipass_instance.k8s_master ]
}

output "cluster_nodes" {

    value = {
        master = multipass_instance.k8s_master.ipv4
        workers = multipass_instance.k8s_worker[*].ipv4
    }
}