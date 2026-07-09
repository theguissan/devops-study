[control_plane]
control-plane ansible_host=${control_plane_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${ssh_private_key_path}

[workers]
%{ for name, ip in workers ~}
${name} ansible_host=${ip} ansible_user=ubuntu ansible_ssh_private_key_file=${ssh_private_key_path}
%{ endfor ~}

[k8s_cluster:children]
control_plane
workers