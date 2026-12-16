resource "iosxe_wireless_system" "wireless_system" {
  for_each = { for device in local.devices : device.name => device if try(local.device_config[device.name].wireless.management_interface_type, null) != null && try(local.device_config[device.name].wireless.management_interface_id, null) != null }
  device   = each.value.name

  interface_name = format("%s%s",
    try(local.device_config[each.value.name].wireless.management_interface_type, null),
    try(local.device_config[each.value.name].wireless.management_interface_id, null)
  )

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_interface_vlan.vlan,
    iosxe_interface_ethernet.ethernet,
    iosxe_interface_port_channel.port_channel,
    iosxe_interface_loopback.loopback,
  ]
}

locals {
  # The controller stores MACs in lowercase colon form (00:00:00:00:0c:01).
  # Accept CLI dotted (0000.0000.0c01), colon, hyphen or bare
  # (000000000c01) input in any case: strip the separators, lowercase, and
  # regroup the 12 hex digits in pairs. Anything that does not leave exactly
  # 12 hex digits is passed through unchanged so the provider's MAC pattern
  # rejects it instead of it being silently truncated.
  wireless_mobility_raw = {
    for device in local.devices : device.name => local.device_config[device.name].wireless.mobility
    if try(local.device_config[device.name].wireless.mobility, null) != null
  }
  # Raw MAC -> normalized MAC, for the local MAC and every member MAC.
  wireless_mobility_macs = {
    for raw in distinct(flatten([
      for mob in values(local.wireless_mobility_raw) : concat(
        try(mob.mac_address, null) == null ? [] : [mob.mac_address],
        [for m in try(mob.group_members, []) : m.mac_address],
      )
      ])) : raw => (
      length(replace(raw, "/[^0-9A-Fa-f]/", "")) == 12
      ? join(":", regexall("[0-9a-f]{2}", lower(replace(raw, "/[^0-9A-Fa-f]/", ""))))
      : raw
    )
  }
  wireless_mobility = {
    for name, mob in local.wireless_mobility_raw : name => {
      group_name               = try(mob.group_name, null)
      mac_address              = try(local.wireless_mobility_macs[mob.mac_address], null)
      group_keepalive_interval = try(mob.group_keepalive_interval, null)
      group_keepalive_count    = try(mob.group_keepalive_count, null)
      dscp                     = try(mob.dscp, null)
      group_members = try(length(mob.group_members) == 0, true) ? null : [
        for m in mob.group_members : {
          mac_address = local.wireless_mobility_macs[m.mac_address]
          ip          = try(m.ip, null)
          # Over NETCONF an omitted nat-ip is stored as 0.0.0.0, while the CLI
          # stores the member's ip. Send ip (also for an explicit null) so both
          # paths give the same result. An explicit 0.0.0.0 means "no public
          # IP": it is the YANG default and the only nat-ip several peers may
          # share, the controller does not return it in get-config, so it is
          # sent as null to keep plans clean. It is IPv4-only; the schema only
          # accepts valid IPs and IPv4 has no other spelling of 0.0.0.0.
          public_ip            = try(coalesce(try(m.public_ip, null), m.ip) == "0.0.0.0" ? null : coalesce(try(m.public_ip, null), m.ip), null)
          group                = try(m.group, null)
          ssc_hash             = try(m.ssc_hash, null)
          data_link_encryption = try(m.data_link_encryption, null)
        }
      ]
    }
  }
}

resource "iosxe_wireless_mobility" "wireless_mobility" {
  for_each = local.wireless_mobility
  device   = each.key

  group_name               = each.value.group_name
  mac_address              = each.value.mac_address
  group_keepalive_interval = each.value.group_keepalive_interval
  group_keepalive_count    = each.value.group_keepalive_count
  dscp                     = each.value.dscp
  group_members            = each.value.group_members

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

locals {
  wireless_ap_upgrade_staggered_map = {
    "1"        = "ap-stgd-upg-percent-1"
    "5"        = "ap-staggered-upgrade-percent-5"
    "15"       = "ap-staggered-upgrade-percent-15"
    "25"       = "ap-staggered-upgrade-percent-25"
    "one-shot" = "ap-staggered-upgrade-one-shot"
    "serial"   = "ap-stgd-upg-serial"
  }

  # Controller-wide wireless settings per device.
  wireless_global = {
    for device in local.devices : device.name => try(local.device_config[device.name].wireless, {})
  }

  # YANG defaults (Cisco-IOS-XE-wireless-general/apf/location/rogue/rfid-cfg, 17.15.1 and
  # 17.18.1). The controller omits a leaf at its default from get-config, so a value equal
  # to its default is sent as null and the device keeps its default; otherwise every such
  # value shows a diff on every plan. dot1x-login-count-check and is-priming-ctrlr have no
  # YANG default and are absent (false) at factory.
  wireless_global_yang_defaults = {
    mfp                                               = false
    mfp_ap_impersonation                              = false
    ap_upgrade_staggered                              = "ap-staggered-upgrade-percent-15"
    ap_upgrade_staggered_client_deauth                = true
    ap_upgrade_staggered_client_steering              = true
    disable_client_ipv6                               = false
    feature_usage                                     = false
    network_assurance                                 = false
    network_assurance_url                             = ""
    network_assurance_icap_server_port                = 0
    rf_network                                        = "default"
    probe_limit                                       = 2
    probe_limit_interval                              = 500
    load_balance_ap_method_rf                         = false
    client_onboarding_event                           = false
    mgmt_via_wireless                                 = false
    security_dot1x_eapol_key_timeout                  = 1000
    security_dot1x_eapol_key_retries                  = 2
    security_dot1x_group_key_interval                 = 3600
    security_dot1x_max_login_ignore_identity_response = false
    fra_interval                                      = 1
    priming_controller                                = false
    tag_persistency                                   = false
    nmsp                                              = false
    nmsp_notification_interval_rssi_rfid              = 2
    wps_rogue_network_assurance                       = false
    location_expiry_tags                              = 5
    multicast                                         = false
    multicast_mode                                    = false
    multicast_group_ipv4_address                      = "0.0.0.0"
    multicast_non_ip                                  = false
    broadcast                                         = false
    media_stream_multicast_direct                     = false
  }

  # Data model value per provider attribute, converted to the provider's form (null when unset).
  wireless_global_values = {
    for name, w in local.wireless_global : name => {
      mfp                                               = try(w.wps_mfp, null)
      mfp_ap_impersonation                              = try(w.wps_mfp_ap_impersonation, null)
      ap_upgrade_staggered                              = try(local.wireless_ap_upgrade_staggered_map[tostring(w.ap_upgrade_staggered)], null)
      ap_upgrade_staggered_client_deauth                = try(w.ap_upgrade_staggered_client_deauth, null)
      ap_upgrade_staggered_client_steering              = try(w.ap_upgrade_staggered_client_steering, null)
      disable_client_ipv6                               = try(!w.ipv6_client, null)
      feature_usage                                     = try(w.feature_usage_enable, null)
      network_assurance                                 = try(w.network_assurance_enable, null)
      network_assurance_url                             = try(w.network_assurance_url, null)
      network_assurance_icap_server_port                = try(w.network_assurance_icap_server_port, null)
      rf_network                                        = try(w.rf_network, null)
      probe_limit                                       = try(w.probe_limit, null)
      probe_limit_interval                              = try(w.probe_limit_interval, null)
      load_balance_ap_method_rf                         = try(w.load_balance_ap_method == "rf", null)
      client_onboarding_event                           = try(w.client_onboarding_event, null)
      mgmt_via_wireless                                 = try(w.mgmt_via_wireless, null)
      security_dot1x_eapol_key_timeout                  = try(w.security_dot1x_eapol_key_timeout, null)
      security_dot1x_eapol_key_retries                  = try(w.security_dot1x_eapol_key_retries, null)
      security_dot1x_group_key_interval                 = try(w.security_dot1x_group_key_interval, null)
      security_dot1x_max_login_ignore_identity_response = try(w.security_dot1x_max_login_ignore_identity_response, null)
      fra_interval                                      = try(w.ap_fra_interval, null)
      priming_controller                                = try(w.priming_controller, null)
      tag_persistency                                   = try(w.ap_tag_persistency, null)
      nmsp                                              = try(w.nmsp_enable, null)
      nmsp_notification_interval_rssi_rfid              = try(w.nmsp_notification_interval_rssi_rfid, null)
      wps_rogue_network_assurance                       = try(w.wps_rogue_network_assurance_enable, null)
      location_expiry_tags                              = try(w.location_expiry_tags, null)
      multicast                                         = try(w.multicast, null)
      multicast_mode                                    = try(w.multicast_group, null) != null ? true : null
      multicast_group_ipv4_address                      = try(w.multicast_group, null)
      multicast_non_ip                                  = try(w.multicast_non_ip, null)
      broadcast                                         = try(w.broadcast, null)
      media_stream_multicast_direct                     = try(w.media_stream_multicast_direct, null)
    }
  }

  # Same values with those equal to the YANG default replaced by null.
  wireless_global_send = {
    for name, v in local.wireless_global_values : name => {
      for k, x in v : k => x == local.wireless_global_yang_defaults[k] ? null : x
    }
  }

  wireless_general_attributes  = ["mfp", "mfp_ap_impersonation", "ap_upgrade_staggered", "ap_upgrade_staggered_client_deauth", "ap_upgrade_staggered_client_steering", "disable_client_ipv6", "feature_usage", "network_assurance", "network_assurance_url", "network_assurance_icap_server_port", "multicast", "multicast_mode", "multicast_group_ipv4_address", "multicast_non_ip", "broadcast"]
  wireless_apf_attributes      = ["rf_network", "probe_limit", "probe_limit_interval", "load_balance_ap_method_rf", "client_onboarding_event", "mgmt_via_wireless", "security_dot1x_eapol_key_timeout", "security_dot1x_eapol_key_retries", "security_dot1x_group_key_interval", "security_dot1x_max_login_ignore_identity_response", "fra_interval", "priming_controller", "tag_persistency"]
  wireless_location_attributes = ["nmsp", "nmsp_notification_interval_rssi_rfid"]

  wireless_media_stream_violation_map = { "fallback" = 1, "drop" = 2 }
  # YANG defaults of a media stream group (Cisco-IOS-XE-wireless-mstream-cfg, 17.15.1 and 17.18.1).
  wireless_media_stream_group_yang_defaults = { max_bandwidth = 1000, violation = 2 }
}

# A resource is created when any of its data model attributes is set (even to its
# default), so removing an attribute is an in-place update that returns it to the default.
resource "iosxe_wireless_general" "wireless_general" {
  for_each = { for name, w in local.wireless_global : name => w if length(try(w.exclusionlist, [])) > 0 || anytrue([for k in local.wireless_general_attributes : local.wireless_global_values[name][k] != null]) }
  device   = each.key

  mfp                                  = local.wireless_global_send[each.key].mfp
  mfp_ap_impersonation                 = local.wireless_global_send[each.key].mfp_ap_impersonation
  ap_upgrade_staggered                 = local.wireless_global_send[each.key].ap_upgrade_staggered
  ap_upgrade_staggered_client_deauth   = local.wireless_global_send[each.key].ap_upgrade_staggered_client_deauth
  ap_upgrade_staggered_client_steering = local.wireless_global_send[each.key].ap_upgrade_staggered_client_steering
  disable_client_ipv6                  = local.wireless_global_send[each.key].disable_client_ipv6
  feature_usage                        = local.wireless_global_send[each.key].feature_usage
  network_assurance                    = local.wireless_global_send[each.key].network_assurance
  network_assurance_url                = local.wireless_global_send[each.key].network_assurance_url
  network_assurance_icap_server_port   = local.wireless_global_send[each.key].network_assurance_icap_server_port
  # wireless multicast <ip> sets both multicast_mode and the group; without
  # multicast_group both stay null, so the controller uses multicast-unicast mode.
  multicast                    = local.wireless_global_send[each.key].multicast
  multicast_mode               = local.wireless_global_send[each.key].multicast_mode
  multicast_group_ipv4_address = local.wireless_global_send[each.key].multicast_group_ipv4_address
  multicast_non_ip             = local.wireless_global_send[each.key].multicast_non_ip
  broadcast                    = local.wireless_global_send[each.key].broadcast
  exclusionlist = length(try(each.value.exclusionlist, [])) == 0 ? null : [
    for e in each.value.exclusionlist : {
      mac         = join(":", regexall("[0-9a-f]{2}", lower(replace(e.mac, "/[^0-9A-Fa-f]/", ""))))
      description = try(e.description, null)
    }
  ]

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_apf" "wireless_apf" {
  for_each = { for name, w in local.wireless_global : name => w if anytrue([for k in local.wireless_apf_attributes : local.wireless_global_values[name][k] != null]) }
  device   = each.key

  rf_network                                        = local.wireless_global_send[each.key].rf_network
  probe_limit                                       = local.wireless_global_send[each.key].probe_limit
  probe_limit_interval                              = local.wireless_global_send[each.key].probe_limit_interval
  load_balance_ap_method_rf                         = local.wireless_global_send[each.key].load_balance_ap_method_rf
  client_onboarding_event                           = local.wireless_global_send[each.key].client_onboarding_event
  mgmt_via_wireless                                 = local.wireless_global_send[each.key].mgmt_via_wireless
  security_dot1x_eapol_key_timeout                  = local.wireless_global_send[each.key].security_dot1x_eapol_key_timeout
  security_dot1x_eapol_key_retries                  = local.wireless_global_send[each.key].security_dot1x_eapol_key_retries
  security_dot1x_group_key_interval                 = local.wireless_global_send[each.key].security_dot1x_group_key_interval
  security_dot1x_max_login_ignore_identity_response = local.wireless_global_send[each.key].security_dot1x_max_login_ignore_identity_response
  fra_interval                                      = local.wireless_global_send[each.key].fra_interval
  priming_controller                                = local.wireless_global_send[each.key].priming_controller
  tag_persistency                                   = local.wireless_global_send[each.key].tag_persistency

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

# The controller always keeps at least one country and rejects removing the last one.
# Listed countries are added to those already on the controller. The provider leaves every
# configured country on the controller when this resource is destroyed (for example when
# `country` is removed from the data model); changing the list is an update that removes
# the countries previously listed but no longer listed. A country the data model never
# listed is not managed and stays configured.
resource "iosxe_wireless_country" "wireless_country" {
  for_each  = { for name, w in local.wireless_global : name => w if length(try(w.country, [])) > 0 }
  device    = each.key
  countries = [for c in each.value.country : { country_code = lower(c) }]

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_location" "wireless_location" {
  for_each = { for name, w in local.wireless_global : name => w if anytrue([for k in local.wireless_location_attributes : local.wireless_global_values[name][k] != null]) }
  device   = each.key

  nmsp                                 = local.wireless_global_send[each.key].nmsp
  nmsp_notification_interval_rssi_rfid = local.wireless_global_send[each.key].nmsp_notification_interval_rssi_rfid

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_rogue" "wireless_rogue" {
  for_each = { for name, w in local.wireless_global : name => w if local.wireless_global_values[name].wps_rogue_network_assurance != null }
  device   = each.key

  network_assurance = local.wireless_global_send[each.key].wps_rogue_network_assurance

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_rfid" "wireless_rfid" {
  for_each = { for name, w in local.wireless_global : name => w if local.wireless_global_values[name].location_expiry_tags != null }
  device   = each.key

  location_expiry_tags = local.wireless_global_send[each.key].location_expiry_tags

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

# The controller keeps its global Media Stream record (mstream-glob) and rejects deleting it;
# the provider only removes the multicast-direct setting this resource configured.
resource "iosxe_wireless_media_stream" "wireless_media_stream" {
  for_each = { for name, w in local.wireless_global : name => w if local.wireless_global_values[name].media_stream_multicast_direct != null }
  device   = each.key

  multicast_direct = local.wireless_global_send[each.key].media_stream_multicast_direct

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

# The controller does not allow the address range of an existing group to be changed, so the
# provider recreates a group whose start_ip or end_ip changes.
resource "iosxe_wireless_media_stream_group" "wireless_media_stream_group" {
  for_each = {
    for e in flatten([
      for name, w in local.wireless_global : [
        for g in try(w.media_stream_groups, []) : { key = format("%s/%s", name, g.name), device = name, g = g }
      ]
    ]) : e.key => e
  }
  device = each.value.device

  name             = each.value.g.name
  start_ip_address = each.value.g.start_ip
  end_ip_address   = each.value.g.end_ip
  max_bandwidth    = try(each.value.g.max_bandwidth, null) == local.wireless_media_stream_group_yang_defaults.max_bandwidth ? null : try(each.value.g.max_bandwidth, null)
  violation        = try(local.wireless_media_stream_violation_map[each.value.g.violation], null) == local.wireless_media_stream_group_yang_defaults.violation ? null : try(local.wireless_media_stream_violation_map[each.value.g.violation], null)

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
