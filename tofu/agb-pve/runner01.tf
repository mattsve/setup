# Forgejo Actions runner (ansible `forgejo_runner` role: Docker + dind in
# compose). A disposable build host, so no HA and no replication: it stays on
# pve01, is down while that node reboots, and can be rebuilt and re-registered
# at any time. Created from the Debian cloud image, unlike the adopted VMs.
module "runner01" {
  source = "./modules/ha_vm"

  name      = "runner01"
  vm_id     = 109
  node_name = "pve01"

  bridge = proxmox_sdn_vnet.server.id
  # Pinned: the SLAAC ULA derives from it.
  mac_address = "BC:24:11:6B:21:D2"

  image_file_id          = proxmox_download_file.debian_13_cloud_pve01.id
  vendor_data_file_id    = proxmox_virtual_environment_file.vm_vendor_data["pve01"].id
  ansible_ssh_public_key = var.ansible_ssh_public_key

  tags = ["autologin", "managed-updates", "forgejo-runner"]

  ha = false

  # Needs a DHCP lease from dns01/dns02 (order=1) and the git host.
  startup = {
    order    = 3
    up_delay = 0
  }

  cores     = 2
  memory    = 4096
  disk_size = 40

  depends_on = [proxmox_sdn_applier.applier]
}
