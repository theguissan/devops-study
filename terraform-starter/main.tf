terraform {
	required_providers {
		multipass = {
			source = "todoroff/multipass"
			version = "~> 1.5"
			}
		}
}

provider "multipass" {

	command_timeout = 300
}


resource "multipass_instance" "dev" {

	name = "my-dev-vm"
	cpus = 2
	memory = "4G"
	disk = "20G"
	image = "jammy"

}


output "ip_address" {
	value = multipass_instance.dev.ipv4[0]
}