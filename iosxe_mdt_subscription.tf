locals {
  mdt_subscriptions = flatten([
    for device in local.devices : [
      for sub in try(local.device_config[device.name].mdt_subscriptions, []) : {
        key                     = format("%s/%s", device.name, sub.id)
        device                  = device.name
        subscription_id         = sub.id
        stream                  = try(sub.stream, null)
        encoding                = try(sub.encoding, null)
        source_vrf              = try(sub.source_vrf, null)
        source_address          = try(sub.source_ip, null)
        update_policy_periodic  = try(sub.update_policy_periodic, null)
        update_policy_on_change = try(sub.update_policy_on_change, null)
        filter_xpath            = try(sub.filter_xpath, null)

        receivers = try(length(sub.receivers) == 0, true) ? null : [
          for r in sub.receivers : {
            address  = try(r.ip, null)
            port     = try(r.port, null)
            protocol = try(r.protocol, null)
          }
        ]
      }
    ]
  ])
}
resource "iosxe_mdt_subscription" "mdt_subscription" {
  for_each = { for e in local.mdt_subscriptions : e.key => e }

  device                  = each.value.device
  subscription_id         = each.value.subscription_id
  stream                  = each.value.stream
  encoding                = each.value.encoding
  source_vrf              = each.value.source_vrf
  source_address          = each.value.source_address
  update_policy_periodic  = each.value.update_policy_periodic
  update_policy_on_change = each.value.update_policy_on_change
  filter_xpath            = each.value.filter_xpath
  receivers               = each.value.receivers

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_vrf.vrf,
  ]
}
