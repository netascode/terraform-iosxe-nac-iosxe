locals {
  # One entry per group and address family (interfaces.*.vrrp_v3), as in the CLI
  # `vrrp <group> address-family ipv4|ipv6`.
  interfaces_vrrp_v3_entries = flatten([
    for device in local.devices : concat(
      [
        for int in try(local.device_config[device.name].interfaces.ethernets, []) : [
          for vrrp in try(int.vrrp_v3, []) : {
            key     = format("%s/%s%s/vrrp/%s", device.name, try(int.type, "GigabitEthernet"), trimprefix(int.id, "$string "), vrrp.group_id)
            device  = device.name
            type    = try(int.type, "GigabitEthernet")
            name    = trimprefix(int.id, "$string ")
            managed = try(int.managed, true)
            vrrp    = vrrp
          }
        ]
      ],
      [
        for int in try(local.device_config[device.name].interfaces.vlans, []) : [
          for vrrp in try(int.vrrp_v3, []) : {
            key     = format("%s/%s%s/vrrp/%s", device.name, "Vlan", tostring(int.id), vrrp.group_id)
            device  = device.name
            type    = "Vlan"
            name    = tostring(int.id)
            managed = true
            vrrp    = vrrp
          }
        ]
      ],
      [
        for int in try(local.device_config[device.name].interfaces.port_channels, []) : [
          for vrrp in try(int.vrrp_v3, []) : {
            key     = format("%s/%s%s/vrrp/%s", device.name, "Port-channel", trimprefix(tostring(int.id), "$string "), vrrp.group_id)
            device  = device.name
            type    = "Port-channel"
            name    = trimprefix(tostring(int.id), "$string ")
            managed = true
            vrrp    = vrrp
          }
        ]
      ],
      [
        for int in try(local.device_config[device.name].interfaces.port_channels, []) : [
          for sub in try(int.subinterfaces, []) : [
            for vrrp in try(sub.vrrp_v3, []) : {
              key     = format("%s/Port-channel%s/vrrp/%s", device.name, trimprefix(sub.id, "$string "), vrrp.group_id)
              device  = device.name
              type    = "Port-channel-subinterface/Port-channel"
              name    = trimprefix(sub.id, "$string ")
              managed = true
              vrrp    = vrrp
            }
          ]
        ]
      ]
    )
  ])

  # iosxe_interface_vrrp manages both address families of a group, so the entries of a
  # group are combined: ipv4_* come from its ipv4 entry and ipv6_* from its ipv6 entry.
  interfaces_vrrp_v3_groups = { for e in local.interfaces_vrrp_v3_entries : e.key => e... }

  interfaces_vrrp = [
    for key, entries in local.interfaces_vrrp_v3_groups : {
      key      = key
      device   = entries[0].device
      type     = entries[0].type
      name     = entries[0].name
      managed  = entries[0].managed
      group_id = entries[0].vrrp.group_id
      ipv4     = try([for e in entries : e.vrrp if e.vrrp.address_family == "ipv4"][0], null)
      ipv6     = try([for e in entries : e.vrrp if e.vrrp.address_family == "ipv6"][0], null)
    }
  ]

  interfaces_vrrp_attributes = {
    for v in local.interfaces_vrrp : v.key => {
      device                     = v.device
      type                       = v.type
      name                       = v.name
      managed                    = v.managed
      group_id                   = v.group_id
      ipv4_primary_address       = try(v.ipv4.primary_address, null)
      ipv4_secondary_addresses   = try(length(v.ipv4.secondary_addresses) == 0, true) ? null : [for addr in v.ipv4.secondary_addresses : { address = addr }]
      ipv4_priority              = try(v.ipv4.priority, null)
      ipv4_preempt_delay_minimum = try(v.ipv4.preempt_delay_minimum, null)
      ipv4_timers_advertise      = try(v.ipv4.timers_advertise, null)
      ipv4_description           = try(v.ipv4.description, null)
      ipv4_tracks = try(length(v.ipv4.tracks) == 0, true) ? null : [for t in v.ipv4.tracks : {
        object_id = t.object_id
        decrement = try(t.decrement, null)
        shutdown  = try(t.shutdown, null)
      }]
      ipv4_shutdown              = try(v.ipv4.shutdown, null)
      ipv6_primary_address       = try(v.ipv6.primary_address, null)
      ipv6_prefixes              = try(length(v.ipv6.addresses) == 0, true) ? null : [for prefix in v.ipv6.addresses : { prefix = prefix }]
      ipv6_priority              = try(v.ipv6.priority, null)
      ipv6_preempt_delay_minimum = try(v.ipv6.preempt_delay_minimum, null)
      ipv6_timers_advertise      = try(v.ipv6.timers_advertise, null)
      ipv6_description           = try(v.ipv6.description, null)
      ipv6_tracks = try(length(v.ipv6.tracks) == 0, true) ? null : [for t in v.ipv6.tracks : {
        object_id = t.object_id
        decrement = try(t.decrement, null)
        shutdown  = try(t.shutdown, null)
      }]
      ipv6_shutdown = try(v.ipv6.shutdown, null)
    }
  }
}

# Track objects (system.track_objects) live in iosxe_system, and VRRPv3 groups need
# `fhrp version vrrp v3` (iosxe_fhrp), so the groups are created after both and destroyed
# before them.
resource "iosxe_interface_vrrp" "vrrp" {
  for_each = { for k, v in local.interfaces_vrrp_attributes : k => v if v.managed }

  device                     = each.value.device
  type                       = each.value.type
  name                       = each.value.name
  group_id                   = each.value.group_id
  ipv4_primary_address       = each.value.ipv4_primary_address
  ipv4_secondary_addresses   = each.value.ipv4_secondary_addresses
  ipv4_priority              = each.value.ipv4_priority
  ipv4_preempt_delay_minimum = each.value.ipv4_preempt_delay_minimum
  ipv4_timers_advertise      = each.value.ipv4_timers_advertise
  ipv4_description           = each.value.ipv4_description
  ipv4_tracks                = each.value.ipv4_tracks
  ipv4_shutdown              = each.value.ipv4_shutdown
  ipv6_primary_address       = each.value.ipv6_primary_address
  ipv6_prefixes              = each.value.ipv6_prefixes
  ipv6_priority              = each.value.ipv6_priority
  ipv6_preempt_delay_minimum = each.value.ipv6_preempt_delay_minimum
  ipv6_timers_advertise      = each.value.ipv6_timers_advertise
  ipv6_description           = each.value.ipv6_description
  ipv6_tracks                = each.value.ipv6_tracks
  ipv6_shutdown              = each.value.ipv6_shutdown

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_fhrp.fhrp,
    iosxe_system.system,
    iosxe_interface_ethernet.ethernet,
    iosxe_interface_ethernet.ethernet_sub,
    iosxe_interface_vlan.vlan,
    iosxe_interface_port_channel.port_channel,
    iosxe_interface_port_channel_subinterface.port_channel_subinterface,
  ]
}

resource "iosxe_interface_vrrp" "vrrp_unmanaged" {
  for_each = { for k, v in local.interfaces_vrrp_attributes : k => v if !v.managed }

  device                     = each.value.device
  type                       = each.value.type
  name                       = each.value.name
  group_id                   = each.value.group_id
  ipv4_primary_address       = each.value.ipv4_primary_address
  ipv4_secondary_addresses   = each.value.ipv4_secondary_addresses
  ipv4_priority              = each.value.ipv4_priority
  ipv4_preempt_delay_minimum = each.value.ipv4_preempt_delay_minimum
  ipv4_timers_advertise      = each.value.ipv4_timers_advertise
  ipv4_description           = each.value.ipv4_description
  ipv4_tracks                = each.value.ipv4_tracks
  ipv4_shutdown              = each.value.ipv4_shutdown
  ipv6_primary_address       = each.value.ipv6_primary_address
  ipv6_prefixes              = each.value.ipv6_prefixes
  ipv6_priority              = each.value.ipv6_priority
  ipv6_preempt_delay_minimum = each.value.ipv6_preempt_delay_minimum
  ipv6_timers_advertise      = each.value.ipv6_timers_advertise
  ipv6_description           = each.value.ipv6_description
  ipv6_tracks                = each.value.ipv6_tracks
  ipv6_shutdown              = each.value.ipv6_shutdown

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_fhrp.fhrp,
    iosxe_system.system,
    iosxe_interface_ethernet.ethernet_unmanaged,
  ]

  lifecycle {
    ignore_changes = all
  }
}
