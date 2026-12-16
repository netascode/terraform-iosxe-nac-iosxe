locals {
  wireless_rf_band_map = {
    "24ghz" = "dot11-2-dot-4-ghz-band"
    "5ghz"  = "dot11-5-ghz-band"
    "6ghz"  = "dot11-6-ghz-band"
  }
  wireless_rf_rate_map = {
    "mandatory" = "apf-tx-rate-basic"
    "supported" = "apf-tx-rate-supported"
    "disable"   = "apf-tx-rate-unsupported"
  }
  wireless_rf_rx_sop_map = {
    "auto"   = "rrm-ewlc-rxsensop-threshold-auto"
    "low"    = "rrm-ewlc-rxsensop-threshold-low"
    "medium" = "rrm-ewlc-rxsensop-threshold-medium"
    "high"   = "rrm-ewlc-rxsensop-threshold-high"
    "custom" = "rrm-ewlc-rxsensop-threshold-custom"
  }
  # YAML reads 20, 40, 80 and 160 as numbers, so values are looked up with tostring()
  wireless_rf_chan_width_map = {
    "20"    = "rf-dca-chan-width-20-mhz"
    "40"    = "rf-dca-chan-width-40-mhz"
    "80"    = "rf-dca-chan-width-80-mhz"
    "160"   = "rf-dca-chan-width-160-mhz"
    "80+80" = "rf-dca-chan-width-8080-mhz"
    "best"  = "rf-dca-chan-width-best"
  }
  wireless_rf_chan_width_cap_map = {
    "WIDTH_20MHz"  = "dca-ewlc-chan-width-cap-20-mhz"
    "WIDTH_40MHz"  = "dca-ewlc-chan-width-cap-40-mhz"
    "WIDTH_80MHz"  = "dca-ewlc-chan-width-cap-80-mhz"
    "WIDTH_160MHz" = "dca-ewlc-chan-width-cap-160-mhz"
    "WIDTH_320MHz" = "dca-ewlc-chan-width-cap-320-mhz"
    "WIDTH_MAX"    = "dca-ewlc-chan-width-cap-max"
  }
  wireless_rf_6ghz_discovery_map = {
    "fils-discovery"       = "he-6ghz-fils-discovery"
    "bcast-probe-response" = "he-6ghz-ubpr"
    "none"                 = "he-6ghz-none"
  }

  # YANG defaults (Cisco-IOS-XE-wireless-rf-cfg, identical in 17.15.1 and 17.18.1).
  # The controller omits a leaf at its default from get-config, so a value equal
  # to its default is sent as null and the device keeps its default; otherwise
  # every such value shows a diff on every plan.
  wireless_rf_yang_defaults = {
    data_rate_1m                   = "apf-tx-rate-basic"
    data_rate_2m                   = "apf-tx-rate-basic"
    data_rate_5_5m                 = "apf-tx-rate-basic"
    data_rate_11m                  = "apf-tx-rate-basic"
    data_rate_6m                   = "apf-tx-rate-not-applicable"
    data_rate_9m                   = "apf-tx-rate-supported"
    data_rate_12m                  = "apf-tx-rate-not-applicable"
    data_rate_18m                  = "apf-tx-rate-supported"
    data_rate_24m                  = "apf-tx-rate-not-applicable"
    data_rate_36m                  = "apf-tx-rate-supported"
    data_rate_48m                  = "apf-tx-rate-supported"
    data_rate_54m                  = "apf-tx-rate-supported"
    band_select_client_rssi        = -80
    band_select_cycle_count        = 2
    band_select_cycle_threshold    = 200
    band_select_expire_dual_band   = 60
    band_select_expire_suppression = 20
    coverage_data_rssi_threshold   = -80
    coverage_voice_rssi_threshold  = -80
    coverage_level_global          = 3
    load_balancing_window          = 5
    load_balancing_denial          = 3
    max_clients                    = 200
    tx_power_v1_threshold          = -70
    tx_power_max                   = 30
    tx_power_min                   = -10
    trap_threshold_clients         = 12
    trap_threshold_interference    = 10
    trap_threshold_noise           = -70
    trap_threshold_utilization     = 80
    rx_sop_threshold               = "rrm-ewlc-rxsensop-threshold-auto"
    rx_sop_threshold_custom        = -85
    channel_foreign                = true
    channel_chan_width             = "rf-dca-chan-width-best"
    channel_zero_wait_dfs          = false
    channel_chan_width_minimum     = "dca-ewlc-chan-width-cap-20-mhz"
    channel_chan_width_maximum     = "dca-ewlc-chan-width-cap-max"
    channel_psc                    = false
    dot11ax_multi_bssid_profile    = "default-multi-bssid-profile"
    dot11ax_6ghz_feature           = "he-6ghz-none"
    dot11ax_bcast_probe_interval   = 20
  }

  wireless_rf_profiles = flatten([
    for device in local.devices : [
      for p in try(local.device_config[device.name].wireless.rf_profiles, []) : {
        key                            = format("%s/%s", device.name, p.name)
        device                         = device.name
        name                           = p.name
        band                           = try(local.wireless_rf_band_map[p.band], null)
        status                         = try(!p.shutdown, null)
        description                    = try(p.description, null)
        data_rate_1m                   = try(local.wireless_rf_rate_map[p.rate_1m], null) == local.wireless_rf_yang_defaults.data_rate_1m ? null : try(local.wireless_rf_rate_map[p.rate_1m], null)
        data_rate_2m                   = try(local.wireless_rf_rate_map[p.rate_2m], null) == local.wireless_rf_yang_defaults.data_rate_2m ? null : try(local.wireless_rf_rate_map[p.rate_2m], null)
        data_rate_5_5m                 = try(local.wireless_rf_rate_map[p.rate_5_5m], null) == local.wireless_rf_yang_defaults.data_rate_5_5m ? null : try(local.wireless_rf_rate_map[p.rate_5_5m], null)
        data_rate_11m                  = try(local.wireless_rf_rate_map[p.rate_11m], null) == local.wireless_rf_yang_defaults.data_rate_11m ? null : try(local.wireless_rf_rate_map[p.rate_11m], null)
        data_rate_6m                   = try(local.wireless_rf_rate_map[p.rate_6m], null) == local.wireless_rf_yang_defaults.data_rate_6m ? null : try(local.wireless_rf_rate_map[p.rate_6m], null)
        data_rate_9m                   = try(local.wireless_rf_rate_map[p.rate_9m], null) == local.wireless_rf_yang_defaults.data_rate_9m ? null : try(local.wireless_rf_rate_map[p.rate_9m], null)
        data_rate_12m                  = try(local.wireless_rf_rate_map[p.rate_12m], null) == local.wireless_rf_yang_defaults.data_rate_12m ? null : try(local.wireless_rf_rate_map[p.rate_12m], null)
        data_rate_18m                  = try(local.wireless_rf_rate_map[p.rate_18m], null) == local.wireless_rf_yang_defaults.data_rate_18m ? null : try(local.wireless_rf_rate_map[p.rate_18m], null)
        data_rate_24m                  = try(local.wireless_rf_rate_map[p.rate_24m], null) == local.wireless_rf_yang_defaults.data_rate_24m ? null : try(local.wireless_rf_rate_map[p.rate_24m], null)
        data_rate_36m                  = try(local.wireless_rf_rate_map[p.rate_36m], null) == local.wireless_rf_yang_defaults.data_rate_36m ? null : try(local.wireless_rf_rate_map[p.rate_36m], null)
        data_rate_48m                  = try(local.wireless_rf_rate_map[p.rate_48m], null) == local.wireless_rf_yang_defaults.data_rate_48m ? null : try(local.wireless_rf_rate_map[p.rate_48m], null)
        data_rate_54m                  = try(local.wireless_rf_rate_map[p.rate_54m], null) == local.wireless_rf_yang_defaults.data_rate_54m ? null : try(local.wireless_rf_rate_map[p.rate_54m], null)
        band_select_client_rssi        = try(p.band_select_client_rssi, null) == local.wireless_rf_yang_defaults.band_select_client_rssi ? null : try(p.band_select_client_rssi, null)
        band_select_cycle_count        = try(p.band_select_cycle_count, null) == local.wireless_rf_yang_defaults.band_select_cycle_count ? null : try(p.band_select_cycle_count, null)
        band_select_cycle_threshold    = try(p.band_select_cycle_threshold, null) == local.wireless_rf_yang_defaults.band_select_cycle_threshold ? null : try(p.band_select_cycle_threshold, null)
        band_select_expire_dual_band   = try(p.band_select_expire_dual_band, null) == local.wireless_rf_yang_defaults.band_select_expire_dual_band ? null : try(p.band_select_expire_dual_band, null)
        band_select_expire_suppression = try(p.band_select_expire_suppression, null) == local.wireless_rf_yang_defaults.band_select_expire_suppression ? null : try(p.band_select_expire_suppression, null)
        coverage_data_rssi_threshold   = try(p.coverage_data_rssi_threshold, null) == local.wireless_rf_yang_defaults.coverage_data_rssi_threshold ? null : try(p.coverage_data_rssi_threshold, null)
        coverage_voice_rssi_threshold  = try(p.coverage_voice_rssi_threshold, null) == local.wireless_rf_yang_defaults.coverage_voice_rssi_threshold ? null : try(p.coverage_voice_rssi_threshold, null)
        coverage_level_global          = try(p.coverage_level_global, null) == local.wireless_rf_yang_defaults.coverage_level_global ? null : try(p.coverage_level_global, null)
        load_balancing_window          = try(p.load_balancing_window, null) == local.wireless_rf_yang_defaults.load_balancing_window ? null : try(p.load_balancing_window, null)
        load_balancing_denial          = try(p.load_balancing_denial, null) == local.wireless_rf_yang_defaults.load_balancing_denial ? null : try(p.load_balancing_denial, null)
        max_clients                    = try(p.max_clients, null) == local.wireless_rf_yang_defaults.max_clients ? null : try(p.max_clients, null)
        tx_power_v1_threshold          = try(p.tx_power_v1_threshold, null) == local.wireless_rf_yang_defaults.tx_power_v1_threshold ? null : try(p.tx_power_v1_threshold, null)
        tx_power_max                   = try(p.tx_power_max, null) == local.wireless_rf_yang_defaults.tx_power_max ? null : try(p.tx_power_max, null)
        tx_power_min                   = try(p.tx_power_min, null) == local.wireless_rf_yang_defaults.tx_power_min ? null : try(p.tx_power_min, null)
        trap_threshold_clients         = try(p.trap_threshold_clients, null) == local.wireless_rf_yang_defaults.trap_threshold_clients ? null : try(p.trap_threshold_clients, null)
        trap_threshold_interference    = try(p.trap_threshold_interference, null) == local.wireless_rf_yang_defaults.trap_threshold_interference ? null : try(p.trap_threshold_interference, null)
        trap_threshold_noise           = try(p.trap_threshold_noise, null) == local.wireless_rf_yang_defaults.trap_threshold_noise ? null : try(p.trap_threshold_noise, null)
        trap_threshold_utilization     = try(p.trap_threshold_utilization, null) == local.wireless_rf_yang_defaults.trap_threshold_utilization ? null : try(p.trap_threshold_utilization, null)

        high_density_rx_sop_threshold         = try(local.wireless_rf_rx_sop_map[p.high_density_rx_sop_threshold], null) == local.wireless_rf_yang_defaults.rx_sop_threshold ? null : try(local.wireless_rf_rx_sop_map[p.high_density_rx_sop_threshold], null)
        high_density_rx_sop_threshold_custom  = try(p.high_density_rx_sop_threshold_custom, null) == local.wireless_rf_yang_defaults.rx_sop_threshold_custom ? null : try(p.high_density_rx_sop_threshold_custom, null)
        channel_foreign                       = try(p.channel_foreign, null) == local.wireless_rf_yang_defaults.channel_foreign ? null : try(p.channel_foreign, null)
        channel_chan_width                    = try(local.wireless_rf_chan_width_map[tostring(p.channel_chan_width)], null) == local.wireless_rf_yang_defaults.channel_chan_width ? null : try(local.wireless_rf_chan_width_map[tostring(p.channel_chan_width)], null)
        channel_zero_wait_dfs                 = try(p.channel_zero_wait_dfs, null) == local.wireless_rf_yang_defaults.channel_zero_wait_dfs ? null : try(p.channel_zero_wait_dfs, null)
        channel_chan_width_minimum            = try(local.wireless_rf_chan_width_cap_map[p.channel_chan_width_minimum], null) == local.wireless_rf_yang_defaults.channel_chan_width_minimum ? null : try(local.wireless_rf_chan_width_cap_map[p.channel_chan_width_minimum], null)
        channel_chan_width_maximum            = try(local.wireless_rf_chan_width_cap_map[p.channel_chan_width_maximum], null) == local.wireless_rf_yang_defaults.channel_chan_width_maximum ? null : try(local.wireless_rf_chan_width_cap_map[p.channel_chan_width_maximum], null)
        channel_psc                           = try(p.channel_psc, null) == local.wireless_rf_yang_defaults.channel_psc ? null : try(p.channel_psc, null)
        dot11ax_multi_bssid_profile           = try(p.dot11ax_multi_bssid_profile, null) == local.wireless_rf_yang_defaults.dot11ax_multi_bssid_profile ? null : try(p.dot11ax_multi_bssid_profile, null)
        dot11ax_6ghz_feature                  = try(local.wireless_rf_6ghz_discovery_map[p.dot11ax_6ghz_discovery], null) == local.wireless_rf_yang_defaults.dot11ax_6ghz_feature ? null : try(local.wireless_rf_6ghz_discovery_map[p.dot11ax_6ghz_discovery], null)
        dot11ax_bcast_probe_response_interval = try(p.dot11ax_bcast_probe_response_time_interval, null) == local.wireless_rf_yang_defaults.dot11ax_bcast_probe_interval ? null : try(p.dot11ax_bcast_probe_response_time_interval, null)

        dca_removed_channels = try(length(p.dca_channels_excluded) == 0, true) ? null : [
          for ch in try(p.dca_channels_excluded, []) : {
            channel = ch
          }
        ]

        dca_allowed_channels = try(length(p.dca_channels_allowed) == 0, true) ? null : [
          for ch in try(p.dca_channels_allowed, []) : {
            channel = ch
          }
        ]
      }
    ]
  ])

  # An RF tag uses the built-in RF profiles by default (Cisco-IOS-XE-wireless-rf-cfg,
  # 17.15.1 and 17.18.1). The controller omits a default leaf from get-config, so
  # naming a built-in profile is sent as null to avoid a diff on every plan.
  wireless_rf_tag_yang_defaults = {
    rf_policy_24ghz = "default_rf_24gh"
    rf_policy_5ghz  = "default_rf_5gh"
    rf_policy_6ghz  = "default-rf-profile-6ghz"
  }

  wireless_rf_tags = flatten([
    for device in local.devices : [
      for tag in try(local.device_config[device.name].wireless.rf_tags, []) : {
        key             = format("%s/%s", device.name, tag.name)
        device          = device.name
        name            = tag.name
        description     = try(tag.description, null)
        rf_policy_24ghz = try(tag.rf_policy_24ghz, null) == local.wireless_rf_tag_yang_defaults.rf_policy_24ghz ? null : try(tag.rf_policy_24ghz, null)
        rf_policy_5ghz  = try(tag.rf_policy_5ghz, null) == local.wireless_rf_tag_yang_defaults.rf_policy_5ghz ? null : try(tag.rf_policy_5ghz, null)
        rf_policy_6ghz  = try(tag.rf_policy_6ghz, null) == local.wireless_rf_tag_yang_defaults.rf_policy_6ghz ? null : try(tag.rf_policy_6ghz, null)
      }
    ]
  ])
}

resource "iosxe_wireless_rf_profile" "wireless_rf_profile" {
  for_each = { for e in local.wireless_rf_profiles : e.key => e }

  device                         = each.value.device
  name                           = each.value.name
  band                           = each.value.band
  status                         = each.value.status
  description                    = each.value.description
  data_rate_1m                   = each.value.data_rate_1m
  data_rate_2m                   = each.value.data_rate_2m
  data_rate_5_5m                 = each.value.data_rate_5_5m
  data_rate_11m                  = each.value.data_rate_11m
  data_rate_6m                   = each.value.data_rate_6m
  data_rate_9m                   = each.value.data_rate_9m
  data_rate_12m                  = each.value.data_rate_12m
  data_rate_18m                  = each.value.data_rate_18m
  data_rate_24m                  = each.value.data_rate_24m
  data_rate_36m                  = each.value.data_rate_36m
  data_rate_48m                  = each.value.data_rate_48m
  data_rate_54m                  = each.value.data_rate_54m
  band_select_client_rssi        = each.value.band_select_client_rssi
  band_select_cycle_count        = each.value.band_select_cycle_count
  band_select_cycle_threshold    = each.value.band_select_cycle_threshold
  band_select_expire_dual_band   = each.value.band_select_expire_dual_band
  band_select_expire_suppression = each.value.band_select_expire_suppression
  dca_allowed_channels           = each.value.dca_allowed_channels
  coverage_data_rssi_threshold   = each.value.coverage_data_rssi_threshold
  coverage_voice_rssi_threshold  = each.value.coverage_voice_rssi_threshold
  coverage_level_global          = each.value.coverage_level_global
  load_balancing_window          = each.value.load_balancing_window
  load_balancing_denial          = each.value.load_balancing_denial
  max_clients                    = each.value.max_clients
  tx_power_v1_threshold          = each.value.tx_power_v1_threshold
  tx_power_max                   = each.value.tx_power_max
  tx_power_min                   = each.value.tx_power_min
  trap_threshold_clients         = each.value.trap_threshold_clients
  trap_threshold_interference    = each.value.trap_threshold_interference
  trap_threshold_noise           = each.value.trap_threshold_noise
  trap_threshold_utilization     = each.value.trap_threshold_utilization

  high_density_rx_sop_threshold         = each.value.high_density_rx_sop_threshold
  high_density_rx_sop_threshold_custom  = each.value.high_density_rx_sop_threshold_custom
  dca_removed_channels                  = each.value.dca_removed_channels
  channel_foreign                       = each.value.channel_foreign
  channel_chan_width                    = each.value.channel_chan_width
  channel_zero_wait_dfs                 = each.value.channel_zero_wait_dfs
  channel_chan_width_minimum            = each.value.channel_chan_width_minimum
  channel_chan_width_maximum            = each.value.channel_chan_width_maximum
  channel_psc                           = each.value.channel_psc
  dot11ax_multi_bssid_profile           = each.value.dot11ax_multi_bssid_profile
  dot11ax_6ghz_feature                  = each.value.dot11ax_6ghz_feature
  dot11ax_bcast_probe_response_interval = each.value.dot11ax_bcast_probe_response_interval

  # A 6 GHz RF profile can reference a Multi-BSSID profile, so the Multi-BSSID
  # profiles are created first and destroyed last.
  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_wireless_multi_bssid_profile.wireless_multi_bssid_profile,
  ]
}

resource "iosxe_wireless_rf_tag" "wireless_rf_tag" {
  for_each = { for e in local.wireless_rf_tags : e.key => e }

  device          = each.value.device
  name            = each.value.name
  description     = each.value.description
  rf_policy_24ghz = each.value.rf_policy_24ghz
  rf_policy_5ghz  = each.value.rf_policy_5ghz
  rf_policy_6ghz  = each.value.rf_policy_6ghz

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_wireless_rf_profile.wireless_rf_profile,
  ]
}

locals {
  # dot11ax / dot11be are lists of enabled CLI keywords (explicit-set rule):
  # - list present: every boolean in its set is written, true when its keyword is
  #   listed and false otherwise (OFDMA/MU-MIMO default to true on the device, so
  #   leaving them out turns them off);
  # - list absent: contains() fails inside try(), so every boolean in that set is
  #   null and the device default applies.
  wireless_multi_bssid_profiles = flatten([
    for device in local.devices : [
      for mb in try(local.device_config[device.name].wireless.multi_bssid_profiles, []) : {
        key                     = format("%s/%s", device.name, mb.name)
        device                  = device.name
        name                    = mb.name
        description             = try(mb.description, null)
        dot11ax_downlink_ofdma  = try(contains(mb.dot11ax, "downlink-ofdma"), null)
        dot11ax_uplink_ofdma    = try(contains(mb.dot11ax, "uplink-ofdma"), null)
        dot11ax_downlink_mumimo = try(contains(mb.dot11ax, "downlink-mumimo"), null)
        dot11ax_uplink_mumimo   = try(contains(mb.dot11ax, "uplink-mumimo"), null)
        dot11ax_target_waketime = try(contains(mb.dot11ax, "target-waketime"), null)
        dot11ax_twt_broadcast   = try(contains(mb.dot11ax, "twt-broadcast"), null)
        dot11be_downlink_ofdma  = try(contains(mb.dot11be, "downlink-ofdma"), null)
        dot11be_uplink_ofdma    = try(contains(mb.dot11be, "uplink-ofdma"), null)
        dot11be_downlink_mumimo = try(contains(mb.dot11be, "downlink-mumimo"), null)
        dot11be_uplink_mumimo   = try(contains(mb.dot11be, "uplink-mumimo"), null)
        dot11be_ofdma_multi_ru  = try(contains(mb.dot11be, "ofdma-multi-ru"), null)
      }
    ]
  ])
}

# The built-in default-multi-bssid-profile may be listed to edit it. The provider
# treats it as a built-in object: a destroy removes only the managed attributes and
# never deletes the profile, so no module-side guard is needed.
resource "iosxe_wireless_multi_bssid_profile" "wireless_multi_bssid_profile" {
  for_each = { for e in local.wireless_multi_bssid_profiles : e.key => e }

  device                  = each.value.device
  name                    = each.value.name
  description             = each.value.description
  dot11ax_downlink_ofdma  = each.value.dot11ax_downlink_ofdma
  dot11ax_uplink_ofdma    = each.value.dot11ax_uplink_ofdma
  dot11ax_downlink_mumimo = each.value.dot11ax_downlink_mumimo
  dot11ax_uplink_mumimo   = each.value.dot11ax_uplink_mumimo
  dot11ax_target_waketime = each.value.dot11ax_target_waketime
  dot11ax_twt_broadcast   = each.value.dot11ax_twt_broadcast
  dot11be_downlink_ofdma  = each.value.dot11be_downlink_ofdma
  dot11be_uplink_ofdma    = each.value.dot11be_uplink_ofdma
  dot11be_downlink_mumimo = each.value.dot11be_downlink_mumimo
  dot11be_uplink_mumimo   = each.value.dot11be_uplink_mumimo
  dot11be_ofdma_multi_ru  = each.value.dot11be_ofdma_multi_ru

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
