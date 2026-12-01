# Container templates are per node (local, non-shared storage), so each
# node that hosts a container built from one needs its own download.
resource "proxmox_download_file" "debian_13_standard_pve02" {
  content_type = "vztmpl"
  datastore_id = "local"
  node_name    = "pve02"
  url          = "http://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
  file_name    = "debian-13-standard_13.6-1_amd64.tar.zst"

  checksum           = "4c0c27ca6ceab5ef0b84db57825a00f26157ef1854bafe97297813e1cbe8ecb8cc9c453cab6b3b0efe1ba193a50c47ece1e41d950e411b8730b835b71e9e754b"
  checksum_algorithm = "sha512"

  # Skip re-querying the URL on refresh; the pinned checksum guarantees content.
  overwrite = false
}

resource "proxmox_download_file" "debian_13_standard_pve03" {
  content_type = "vztmpl"
  datastore_id = "local"
  node_name    = "pve03"
  url          = "http://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
  file_name    = "debian-13-standard_13.6-1_amd64.tar.zst"

  checksum           = "4c0c27ca6ceab5ef0b84db57825a00f26157ef1854bafe97297813e1cbe8ecb8cc9c453cab6b3b0efe1ba193a50c47ece1e41d950e411b8730b835b71e9e754b"
  checksum_algorithm = "sha512"

  overwrite = false
}

# Debian 13 cloud image that new VMs are created from. Stored as "iso" content
# with an .img name so no extra content type has to be enabled on "local"; the
# build is pinned by date and checksum. Per node, like the container templates.
resource "proxmox_download_file" "debian_13_cloud_pve01" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = "pve01"
  url          = "https://cloud.debian.org/images/cloud/trixie/20261130-2678/debian-13-genericcloud-amd64-20261130-2678.qcow2"
  file_name    = "debian-13-genericcloud-amd64-20261130-2678.img"

  checksum           = "f5bb8e84eb2b99de53f38b2cfaad68364bdcebace3007235c367678f03b628d18b09fc20ee214c25c85a6f3e6eb4cdb68fce9978337e8939ca1f35d76ecf8407"
  checksum_algorithm = "sha512"

  overwrite = false
}

# Cloud-init vendor data installing qemu-guest-agent. Snippets live on each
# node's own "local" storage (needs the "snippets" content type) and VMs
# reference them by path, so every failover target needs a copy.
resource "proxmox_virtual_environment_file" "vm_vendor_data" {
  for_each = toset(["pve01", "pve02", "pve03"])

  content_type = "snippets"
  datastore_id = "local"
  node_name    = each.key

  source_raw {
    file_name = "vm-vendor-data.yaml"
    data      = <<-EOF
      #cloud-config
      runcmd:
        - apt-get update
        - apt-get install -y qemu-guest-agent
        - systemctl enable --now qemu-guest-agent
    EOF
  }
}
