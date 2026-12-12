locals {
  # Values of the well-known communities (RFC 1997, RFC 8326), which IOS-XE uses
  # to order the communities of a standard community list entry.
  community_list_well_known_values = {
    "internet"     = 0
    "gshut"        = 4294901760
    "no-export"    = 4294967041
    "no-advertise" = 4294967042
    "local-AS"     = 4294967043
  }

  community_lists_standard = flatten([
    for device in local.devices : [
      for community_list in try(local.device_config[device.name].community_lists.standard, []) : {
        key    = format("%s/%s", device.name, community_list.name)
        device = device.name

        name = community_list.name
        # One "<action> <communities>" line per entry, in order. IOS-XE sorts the
        # communities of a line by their 32-bit value, so they are sorted the same
        # way here; otherwise the stored line differs and every plan shows a change.
        entries = try(length(community_list.entries) == 0, true) ? null : [for e in community_list.entries : {
          entry = join(" ", concat([e.action], [
            for k in sort([
              for c in distinct(try(e.communities, [])) : format("%010d %s",
                contains(keys(local.community_list_well_known_values), c) ? local.community_list_well_known_values[c] : (
                  length(split(":", c)) == 2 ? tonumber(split(":", c)[0]) * 65536 + tonumber(split(":", c)[1]) : tonumber(c)
                ),
              c)
            ]) : split(" ", k)[1]
          ]))
        }]
      }
    ]
  ])
}

resource "iosxe_community_list_standard" "community_list_standard" {
  for_each = { for e in local.community_lists_standard : e.key => e }
  device   = each.value.device

  name    = each.value.name
  entries = each.value.entries

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

locals {
  community_lists_expanded = flatten([
    for device in local.devices : [
      for community_list in try(local.device_config[device.name].community_lists.expanded, []) : {
        key    = format("%s/%s", device.name, community_list.name)
        device = device.name

        name = community_list.name
        entries = try(length(community_list.entries) == 0, true) ? null : [for e in community_list.entries : {
          action = try(e.action, null)
          regex  = try(e.regex, null)
        }]
      }
    ]
  ])
}

resource "iosxe_community_list_expanded" "community_list_expanded" {
  for_each = { for e in local.community_lists_expanded : e.key => e }
  device   = each.value.device

  name    = each.value.name
  entries = each.value.entries

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
