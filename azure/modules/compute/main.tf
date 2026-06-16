# =============================================================================
# modules/compute/main.tf — skup VM-ova (NIC, opc. javni IP, OS+data disk, cloud-init)
# Napomena: Rocky Linux 9 marketplace slika može zahtijevati prihvat uvjeta
# (az vm image terms accept). Za validate i test to nije potrebno.
# =============================================================================

# Javni IP samo kad je eksplicitno traženo (jump host = jedini javni IP) (I4.8)
resource "azurerm_public_ip" "this" {
  count               = var.create_public_ip ? var.instance_count : 0
  name                = "pip-${var.name_prefix}-${format("%02d", count.index + 1)}"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "this" {
  count                 = var.instance_count
  name                  = "nic-${var.name_prefix}-${format("%02d", count.index + 1)}"
  resource_group_name   = var.resource_group_name
  location              = var.location
  ip_forwarding_enabled = var.enable_ip_forwarding

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.static_private_ip == null ? "Dynamic" : "Static"
    private_ip_address            = var.static_private_ip
    public_ip_address_id          = var.create_public_ip ? azurerm_public_ip.this[count.index].id : null
  }

  tags = var.tags
}

# Vezivanje NIC-a na ASG (Moodle instance) radi NSG pravila po ASG-u (I4.7)
resource "azurerm_network_interface_application_security_group_association" "this" {
  count                         = length(var.application_security_group_ids) > 0 ? var.instance_count : 0
  network_interface_id          = azurerm_network_interface.this[count.index].id
  application_security_group_id = var.application_security_group_ids[0]
}

# Data disk (uz OS disk = 2 managed diska po instanci) (I4.5)
resource "azurerm_managed_disk" "data" {
  count                = var.instance_count
  name                 = "disk-${var.name_prefix}-${format("%02d", count.index + 1)}-data"
  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_type = var.disk_type
  create_option        = "Empty"
  disk_size_gb         = var.data_disk_size_gb
  tags                 = var.tags
}

resource "azurerm_linux_virtual_machine" "this" {
  count                 = var.instance_count
  name                  = "vm-${var.name_prefix}-${format("%02d", count.index + 1)}"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.this[count.index].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  # Managed Identity (npr. za pristup Blob/Files pohrani bez tajni) (I4.6)
  dynamic "identity" {
    for_each = length(var.identity_ids) > 0 ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = var.identity_ids
    }
  }

  os_disk {
    name                 = "disk-${var.name_prefix}-${format("%02d", count.index + 1)}-os"
    caching              = "ReadWrite"
    storage_account_type = var.disk_type
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  custom_data = base64encode(templatefile("${path.module}/cloud-init.yaml.tftpl", {
    role           = var.role
    data_mount     = var.data_mount
    data_disk_lun  = 0
    mount_storage  = var.mount_storage
    blob_account   = var.blob_account
    blob_container = var.blob_container
    file_share     = var.file_share
    install_moodle = var.install_moodle
    moodle_url     = var.moodle_version_url
  }))

  tags = var.tags
}

# Pričvršćivanje data diska na pripadni VM
resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  count              = var.instance_count
  managed_disk_id    = azurerm_managed_disk.data[count.index].id
  virtual_machine_id = azurerm_linux_virtual_machine.this[count.index].id
  lun                = 0
  caching            = "ReadWrite"
}
