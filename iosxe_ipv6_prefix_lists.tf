locals {
  ipv6_prefix_lists = flatten([
    for device in local.devices : [
      for prefix_list in try(local.device_config[device.name].ipv6_prefix_lists, []) : {
        key    = format("%s/%s", device.name, prefix_list.name)
        device = device.name

        prefixes = try(length(prefix_list.seqs) == 0, true) ? null : [for e in prefix_list.seqs : {
          name   = try(prefix_list.name, null)
          seq    = try(e.seq, null)
          action = try(e.action, null)
          ip     = try(e.prefix, null)
          ge     = try(e.greater_equal, null)
          le     = try(e.less_equal, null)
        }]

        prefix_list_description = try(prefix_list.description != null ?
          [{
            name        = try(prefix_list.name, null)
            description = try(prefix_list.description, null)
          }] : null, null
        )
      }
    ]
  ])
}



resource "iosxe_ipv6_prefix_list" "ipv6_prefix_list" {
  for_each = { for e in local.ipv6_prefix_lists : e.key => e }
  device   = each.value.device
  # Each instance owns one prefix list in a container shared with the others,
  # so destroy must remove only this instance's entries.
  delete_mode = "attributes"

  prefixes                = each.value.prefixes
  prefix_list_description = each.value.prefix_list_description

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
