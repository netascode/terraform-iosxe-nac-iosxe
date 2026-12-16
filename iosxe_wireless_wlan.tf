locals {
  # ft-mode defaults to dot11r-adaptive-enabled, psk-key-type to key-ascii and
  # qos-wmm-status to apf-vap-wme-allowed (Cisco-IOS-XE-wireless-wlan-cfg).
  # The device omits a default leaf from get-config, so sending it would show
  # a diff on every plan; send nothing instead and let the device apply its
  # default.
  wireless_wlan_ft_map  = { enabled = "dot11r-enabled", adaptive = null, disabled = "dot11r-disabled" }
  wireless_wlan_p2p_map = { drop = "p2p-blocking-action-drop", "forward-upstream" = "p2p-blocking-action-fwdup" }
  wireless_wlan_wmm_map = { allowed = null, require = "apf-vap-wme-required", disabled = "apf-vap-wme-disabled" }
  wireless_wlan_psk_map = { ascii = null, hex = "key-hex" }
  # pmf-options defaults to apf-vap-pmf-disabled, which the device omits from
  # get-config, so PMF disabled is expressed by leaving security_pmf unset.
  wireless_wlan_pmf_map  = { mandatory = "apf-vap-pmf-required", optional = "apf-vap-pmf-optional" }
  wireless_wlan_band_map = { "24ghz" = "dot11-2-dot-4-ghz-band", "5ghz" = "dot11-5-ghz-band", "6ghz" = "dot11-6-ghz-band" }

  wireless_wlan_profiles = flatten([
    for device in local.devices : [
      for wlan in try(local.device_config[device.name].wireless.wlan_profiles, []) : {
        key            = format("%s/%s", device.name, wlan.name)
        device         = device.name
        profile_name   = wlan.name
        wlan_id        = wlan.wlan_id
        ssid           = wlan.ssid
        wlan_status    = try(wlan.shutdown, null) == null ? null : !wlan.shutdown
        broadcast_ssid = try(wlan.broadcast_ssid, null)
        ccx_aironet_ie = try(wlan.ccx_aironet_iesupport, null)
        peer_blocking  = try(local.wireless_wlan_p2p_map[wlan.peer_blocking], null)

        # security_wpa_akm -> twelve provider booleans (explicit-set rule)
        security_wpa_akm_dot1x          = try(contains(wlan.security_wpa_akm, "dot1x") ? true : false, null)
        security_wpa_akm_ft_dot1x       = try(contains(wlan.security_wpa_akm, "ft-dot1x") ? true : false, null)
        security_wpa_akm_psk            = try(contains(wlan.security_wpa_akm, "psk") ? true : false, null)
        security_wpa_akm_ft_psk         = try(contains(wlan.security_wpa_akm, "ft-psk") ? true : false, null)
        security_wpa_akm_sae            = try(contains(wlan.security_wpa_akm, "sae") ? true : false, null)
        security_wpa_akm_ft_sae         = try(contains(wlan.security_wpa_akm, "ft-sae") ? true : false, null)
        security_wpa_akm_dot1x_sha256   = try(contains(wlan.security_wpa_akm, "dot1x-sha256") ? true : false, null)
        security_wpa_akm_owe            = try(contains(wlan.security_wpa_akm, "owe") ? true : false, null)
        security_wpa_akm_suite_b        = try(contains(wlan.security_wpa_akm, "suiteb") ? true : false, null)
        security_wpa_akm_suite_b_192    = try(contains(wlan.security_wpa_akm, "suiteb-192") ? true : false, null)
        security_wpa_akm_sae_ext_key    = try(contains(wlan.security_wpa_akm, "sae-ext-key") ? true : false, null)
        security_wpa_akm_ft_sae_ext_key = try(contains(wlan.security_wpa_akm, "ft-sae-ext-key") ? true : false, null)

        # security_wpa_wpa2_ciphers -> three provider booleans (explicit-set rule)
        security_wpa_wpa2_ciphers_aes     = try(contains(wlan.security_wpa_wpa2_ciphers, "aes") ? true : false, null)
        security_wpa_wpa2_ciphers_gcmp128 = try(contains(wlan.security_wpa_wpa2_ciphers, "gcmp128") ? true : false, null)
        security_wpa_wpa2_ciphers_gcmp256 = try(contains(wlan.security_wpa_wpa2_ciphers, "gcmp256") ? true : false, null)

        security_wpa                          = try(wlan.security_wpa, null)
        security_wpa_wpa2                     = try(wlan.security_wpa_wpa2, null)
        security_wpa_wpa3                     = try(wlan.security_wpa_wpa3, null)
        security_pmf                          = try(local.wireless_wlan_pmf_map[wlan.security_pmf], null)
        security_wpa_psk_key_format           = try(local.wireless_wlan_psk_map[wlan.security_wpa_psk_key_format], null)
        security_wpa_psk_key_encryption       = try(wlan.security_wpa_psk_key, null) != null ? "clear" : null
        security_wpa_psk_key                  = try(wlan.security_wpa_psk_key, null)
        security_dot1x_authentication_list    = try(wlan.security_dot1x_authentication_list, null)
        security_web_auth                     = try(wlan.security_web_auth, null)
        security_web_auth_authentication_list = try(wlan.security_web_auth_authentication_list, null)
        security_web_auth_parameter_map       = try(wlan.security_web_auth_parameter_map, null)
        security_ft                           = try(local.wireless_wlan_ft_map[wlan.security_ft], null)
        security_ft_over_the_ds               = try(wlan.security_ft_over_the_ds, null)
        mac_filtering                         = try(wlan.mac_filtering, null)
        load_balance                          = try(wlan.load_balance, null)
        wmm                                   = try(local.wireless_wlan_wmm_map[wlan.wmm], null)
        radio_policies = try(length(wlan.radio_policy) == 0, true) ? null : [
          for b in wlan.radio_policy : { band = local.wireless_wlan_band_map[b] }
        ]
        bss_transition                 = try(wlan.bss_transition, null)
        bss_max_idle                   = try(wlan.bssmaxidle, null)
        dms                            = try(wlan.dms, null)
        assisted_roaming_neighbor_list = try(wlan.assisted_roaming_neighbor_list, null)
        okc                            = try(wlan.okc, null)
        # channel_scan_defer_priority lists every priority that defers off-channel
        # scanning; when it is set, each priority is sent explicitly (5 and 6 are
        # on by default, so leaving them out turns them off). Without it the
        # device keeps its settings.
        channel_scan_defer_priority_0 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 0), null)
        channel_scan_defer_priority_1 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 1), null)
        channel_scan_defer_priority_2 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 2), null)
        channel_scan_defer_priority_3 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 3), null)
        channel_scan_defer_priority_4 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 4), null)
        channel_scan_defer_priority_5 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 5), null)
        channel_scan_defer_priority_6 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 6), null)
        channel_scan_defer_priority_7 = try(contains([for p in wlan.channel_scan_defer_priority : tonumber(p)], 7), null)
        chd                           = try(wlan.chd, null)
        dot11ax_target_waketime       = try(wlan.dot11ax_target_waketime, null)
        dot11ax_twt_broadcast_support = try(wlan.dot11ax_twt_broadcast_support, null)
        media_stream_multicast_direct = try(wlan.media_stream_multicast_direct, null)
        # multicast buffer <n> sets both leaves
        multicast_buffer_enable = try(wlan.multicast_buffer, null) == null ? null : true
        multicast_buffer_value  = try(wlan.multicast_buffer, null)
      }
    ]
  ])
}

resource "iosxe_wireless_wlan_profile" "wireless_wlan_profile" {
  for_each = { for e in local.wireless_wlan_profiles : e.key => e }

  device                                = each.value.device
  profile_name                          = each.value.profile_name
  wlan_id                               = each.value.wlan_id
  ssid                                  = each.value.ssid
  wlan_status                           = each.value.wlan_status
  broadcast_ssid                        = each.value.broadcast_ssid
  ccx_aironet_ie                        = each.value.ccx_aironet_ie
  peer_blocking                         = each.value.peer_blocking
  security_wpa_akm_dot1x                = each.value.security_wpa_akm_dot1x
  security_wpa_akm_ft_dot1x             = each.value.security_wpa_akm_ft_dot1x
  security_wpa_akm_psk                  = each.value.security_wpa_akm_psk
  security_wpa_akm_ft_psk               = each.value.security_wpa_akm_ft_psk
  security_wpa_akm_sae                  = each.value.security_wpa_akm_sae
  security_wpa_akm_ft_sae               = each.value.security_wpa_akm_ft_sae
  security_wpa_akm_dot1x_sha256         = each.value.security_wpa_akm_dot1x_sha256
  security_wpa_akm_owe                  = each.value.security_wpa_akm_owe
  security_wpa_akm_suite_b              = each.value.security_wpa_akm_suite_b
  security_wpa_akm_suite_b_192          = each.value.security_wpa_akm_suite_b_192
  security_wpa_akm_sae_ext_key          = each.value.security_wpa_akm_sae_ext_key
  security_wpa_akm_ft_sae_ext_key       = each.value.security_wpa_akm_ft_sae_ext_key
  security_wpa_wpa2_ciphers_aes         = each.value.security_wpa_wpa2_ciphers_aes
  security_wpa_wpa2_ciphers_gcmp128     = each.value.security_wpa_wpa2_ciphers_gcmp128
  security_wpa_wpa2_ciphers_gcmp256     = each.value.security_wpa_wpa2_ciphers_gcmp256
  security_wpa                          = each.value.security_wpa
  security_wpa_wpa2                     = each.value.security_wpa_wpa2
  security_wpa_wpa3                     = each.value.security_wpa_wpa3
  security_pmf                          = each.value.security_pmf
  security_wpa_psk_key_format           = each.value.security_wpa_psk_key_format
  security_wpa_psk_key_encryption       = each.value.security_wpa_psk_key_encryption
  security_wpa_psk_key                  = each.value.security_wpa_psk_key
  security_dot1x_authentication_list    = each.value.security_dot1x_authentication_list
  security_web_auth                     = each.value.security_web_auth
  security_web_auth_authentication_list = each.value.security_web_auth_authentication_list
  security_web_auth_parameter_map       = each.value.security_web_auth_parameter_map
  security_ft                           = each.value.security_ft
  security_ft_over_the_ds               = each.value.security_ft_over_the_ds
  mac_filtering                         = each.value.mac_filtering
  load_balance                          = each.value.load_balance
  wmm                                   = each.value.wmm
  radio_policies                        = each.value.radio_policies
  bss_transition                        = each.value.bss_transition
  bss_max_idle                          = each.value.bss_max_idle
  dms                                   = each.value.dms
  assisted_roaming_neighbor_list        = each.value.assisted_roaming_neighbor_list
  okc                                   = each.value.okc
  channel_scan_defer_priority_0         = each.value.channel_scan_defer_priority_0
  channel_scan_defer_priority_1         = each.value.channel_scan_defer_priority_1
  channel_scan_defer_priority_2         = each.value.channel_scan_defer_priority_2
  channel_scan_defer_priority_3         = each.value.channel_scan_defer_priority_3
  channel_scan_defer_priority_4         = each.value.channel_scan_defer_priority_4
  channel_scan_defer_priority_5         = each.value.channel_scan_defer_priority_5
  channel_scan_defer_priority_6         = each.value.channel_scan_defer_priority_6
  channel_scan_defer_priority_7         = each.value.channel_scan_defer_priority_7
  chd                                   = each.value.chd
  dot11ax_target_waketime               = each.value.dot11ax_target_waketime
  dot11ax_twt_broadcast_support         = each.value.dot11ax_twt_broadcast_support
  media_stream_multicast_direct         = each.value.media_stream_multicast_direct
  multicast_buffer_enable               = each.value.multicast_buffer_enable
  multicast_buffer_value                = each.value.multicast_buffer_value

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

locals {
  wireless_pp_anchor_map = { 1 = "export-anchor-primary", 2 = "export-anchor-secondary", 3 = "export-anchor-tertiary" }

  # Policy profile timeout defaults (Cisco-IOS-XE-wireless-wlan-cfg, 17.15 and
  # 17.18). The controller omits a leaf at its default from get-config, so a
  # value equal to its default is sent as null and the device keeps its default;
  # otherwise each one shows a diff on every plan.
  wireless_policy_profile_device_defaults = {
    session_timeout       = 28800
    idle_timeout          = 300
    exclusionlist_timeout = 60
  }

  # autoqos mode CLI tokens to YANG enums. There is no token for the default
  # autoqos-disabled, which the controller omits from get-config.
  wireless_policy_profile_autoqos_modes = {
    "enterprise-avc" = "autoqos-enterprise"
    "voice"          = "autoqos-voice"
    "guest"          = "autoqos-guest"
    "fastlane"       = "autoqos-fastlane"
  }

  wireless_policy_profiles = flatten([
    for device in local.devices : [
      for pp in try(local.device_config[device.name].wireless.policy_profiles, []) : {
        key                 = format("%s/%s", device.name, pp.name)
        device              = device.name
        policy_profile_name = pp.name
        description         = try(pp.description, null)
        status              = try(pp.shutdown, null) == null ? null : !pp.shutdown
        # interface-name defaults to "1" (Cisco-IOS-XE-wireless-wlan-cfg); the device
        # omits a default leaf from get-config, so send nothing for VLAN 1.
        vlan                  = try(tostring(pp.vlan), null) == "1" ? null : try(tostring(pp.vlan), null)
        accounting_list       = try(pp.accounting_list, null)
        aaa_override          = try(pp.aaa_override, null)
        nac                   = try(pp.nac, null)
        nac_type              = try(pp.nac, false) ? "nac-support-radius" : null
        session_timeout       = try(pp.session_timeout, null) == local.wireless_policy_profile_device_defaults.session_timeout ? null : try(pp.session_timeout, null)
        idle_timeout          = try(pp.idle_timeout, null) == local.wireless_policy_profile_device_defaults.idle_timeout ? null : try(pp.idle_timeout, null)
        exclusionlist_timeout = try(pp.exclusionlist_timeout, null) == local.wireless_policy_profile_device_defaults.exclusionlist_timeout ? null : try(pp.exclusionlist_timeout, null)
        ipv4_acl              = try(pp.ipv4_acl, null)
        ipv6_acl              = try(pp.ipv6_acl, null)
        service_policy_input  = try(pp.service_policy_input, null)
        service_policy_output = try(pp.service_policy_output, null)
        static_ip_mobility    = try(pp.static_ip_mobility, null)
        dhcp_tlv_caching      = try(pp.dhcp_tlv_caching, null)
        http_tlv_caching      = try(pp.http_tlv_caching, null)
        ipv4_flow_monitors_input = try(length(pp.ipv4_flow_monitors_input) == 0, true) ? null : [
          for m in pp.ipv4_flow_monitors_input : { name = m }
        ]
        ipv4_flow_monitors_output = try(length(pp.ipv4_flow_monitors_output) == 0, true) ? null : [
          for m in pp.ipv4_flow_monitors_output : { name = m }
        ]
        ipv6_flow_monitors_input = try(length(pp.ipv6_flow_monitors_input) == 0, true) ? null : [
          for m in pp.ipv6_flow_monitors_input : { name = m }
        ]
        ipv6_flow_monitors_output = try(length(pp.ipv6_flow_monitors_output) == 0, true) ? null : [
          for m in pp.ipv6_flow_monitors_output : { name = m }
        ]
        autoqos_mode                 = try(local.wireless_policy_profile_autoqos_modes[pp.autoqos_mode], null)
        ipv4_dhcp_required           = try(pp.ipv4_dhcp_required, null)
        ipv4_arp_proxy               = try(pp.ipv4_arp_proxy, null)
        radius_profiling             = try(pp.radius_profiling, null)
        accounting_interim           = try(pp.accounting_interim, null)
        exclusionlist                = try(pp.exclusionlist, null)
        multicast_vlan               = try(pp.multicast_vlan, null)
        service_policy_client_input  = try(pp.service_policy_client_input, null)
        service_policy_client_output = try(pp.service_policy_client_output, null)
        mobility_anchors = try(length(pp.mobility_anchors) == 0, true) ? null : [
          for a in pp.mobility_anchors : {
            ip       = a.ip
            priority = try(local.wireless_pp_anchor_map[a.priority], null)
          }
        ]
      }
    ]
  ])

  wireless_policy_tags = flatten([
    for device in local.devices : [
      for tag in try(local.device_config[device.name].wireless.policy_tags, []) : {
        key         = format("%s/%s", device.name, tag.name)
        device      = device.name
        tag_name    = tag.name
        description = try(tag.description, null)
        wlan_policies = try(length(tag.wlan_policies) == 0, true) ? null : [
          for m in tag.wlan_policies : {
            wlan_profile_name   = m.wlan_profile
            policy_profile_name = m.policy_profile
          }
        ]
      }
    ]
  ])
}

resource "iosxe_wireless_policy_profile" "wireless_policy_profile" {
  for_each = { for e in local.wireless_policy_profiles : e.key => e }

  device                       = each.value.device
  policy_profile_name          = each.value.policy_profile_name
  description                  = each.value.description
  status                       = each.value.status
  vlan                         = each.value.vlan
  accounting_list              = each.value.accounting_list
  aaa_override                 = each.value.aaa_override
  nac                          = each.value.nac
  nac_type                     = each.value.nac_type
  session_timeout              = each.value.session_timeout
  idle_timeout                 = each.value.idle_timeout
  exclusionlist_timeout        = each.value.exclusionlist_timeout
  ipv4_acl                     = each.value.ipv4_acl
  ipv6_acl                     = each.value.ipv6_acl
  ipv4_flow_monitors_input     = each.value.ipv4_flow_monitors_input
  ipv4_flow_monitors_output    = each.value.ipv4_flow_monitors_output
  mobility_anchors             = each.value.mobility_anchors
  service_policy_input         = each.value.service_policy_input
  service_policy_output        = each.value.service_policy_output
  static_ip_mobility           = each.value.static_ip_mobility
  dhcp_tlv_caching             = each.value.dhcp_tlv_caching
  http_tlv_caching             = each.value.http_tlv_caching
  ipv6_flow_monitors_input     = each.value.ipv6_flow_monitors_input
  ipv6_flow_monitors_output    = each.value.ipv6_flow_monitors_output
  autoqos_mode                 = each.value.autoqos_mode
  ipv4_dhcp_required           = each.value.ipv4_dhcp_required
  ipv4_arp_proxy               = each.value.ipv4_arp_proxy
  radius_profiling             = each.value.radius_profiling
  accounting_interim           = each.value.accounting_interim
  exclusionlist                = each.value.exclusionlist
  multicast_vlan               = each.value.multicast_vlan
  service_policy_client_input  = each.value.service_policy_client_input
  service_policy_client_output = each.value.service_policy_client_output

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_wireless_wlan_profile.wireless_wlan_profile,
    iosxe_flow_monitor.flow_monitor,
    iosxe_policy_map.policy_map,
    iosxe_policy_map.policy_map_nested,
    iosxe_wireless_mobility.wireless_mobility,
    iosxe_aaa_accounting.aaa_accounting,
    iosxe_access_list_standard.access_list_standard,
    iosxe_access_list_extended.access_list_extended,
    iosxe_access_list_ipv6.access_list_ipv6,
  ]
}

resource "iosxe_wireless_policy_tag" "wireless_policy_tag" {
  for_each = { for e in local.wireless_policy_tags : e.key => e }

  device        = each.value.device
  tag_name      = each.value.tag_name
  description   = each.value.description
  wlan_policies = each.value.wlan_policies

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_wireless_policy_profile.wireless_policy_profile,
    iosxe_wireless_wlan_profile.wireless_wlan_profile,
  ]
}
