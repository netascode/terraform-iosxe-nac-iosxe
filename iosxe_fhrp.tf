# `fhrp version vrrp v2|v3` (system.fhrp_version_vrrp). VRRPv3 groups (iosxe_interface_vrrp)
# need v3 and depend on this resource.
resource "iosxe_fhrp" "fhrp" {
  for_each = { for device in local.devices : device.name => device if try(local.device_config[device.name].system.fhrp_version_vrrp, null) != null }
  device   = each.value.name

  version_vrrp = local.device_config[each.value.name].system.fhrp_version_vrrp

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
