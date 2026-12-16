locals {
  wireless_dot11_band_map = {
    "24ghz" = "dot11-2-dot-4-ghz-band"
    "5ghz"  = "dot11-5-ghz-band"
    "6ghz"  = "dot11-6-ghz-band"
  }
  wireless_dot11_edca_map = {
    "wmm-default"           = "edca-wmm"
    "svp-voice"             = "edca-spectralink-voice-priority"
    "optimized-voice"       = "edca-voice-optimized"
    "optimized-video-voice" = "edca-video-voice-optimized"
    "custom-voice"          = "edca-custom-voice"
    "fastlane"              = "edca-fastlane"
    "iot-low-latency"       = "edca-iot-low-latency"
  }
  # Built-in default RF profile per band (there is no 6 GHz entry).
  wireless_dot11_default_rf_name = {
    "24ghz" = "default_rf_24gh"
    "5ghz"  = "default_rf_5gh"
  }
  # CleanAir interferer types valid on each band.
  wireless_dot11_cleanair_types = {
    "24ghz" = ["ble-beacon", "bt-discovery", "bt-link", "canopy", "cont-tx", "dect-like", "fh", "inv", "jammer", "mw-oven", "nonstd", "si_fhss", "superag", "tdd-tx", "video", "wimax-fixed", "wimax-mobile", "xbox", "zigbee"]
    "5ghz"  = ["canopy", "cont-tx", "dect-like", "inv", "jammer", "nonstd", "si_fhss", "superag", "tdd-tx", "video", "wimax-fixed", "wimax-mobile"]
    "6ghz"  = ["cont-tx", "video"]
  }

  # YANG defaults (Cisco-IOS-XE-wireless-dot11-cfg and -rf-cfg, identical in 17.15.1
  # and 17.18.1). The controller omits a leaf at its default from get-config, so a
  # value equal to its default is sent as null and the device keeps its default;
  # otherwise every such value shows a diff on every plan. CleanAir detection
  # defaults to enabled for every type except ble-beacon; alarms default to disabled.
  wireless_dot11_yang_defaults = {
    edca_parameters                   = "edca-wmm"
    edca_parameters_client_load_based = true
    cac_voice_acm                     = false
    cac_voice_max_bandwidth           = 75
    cac_voice_sip                     = false
    tsm                               = false
    dtpc                              = true
    cleanair_device                   = true
    cleanair_alarm_air_quality        = false
    cleanair_alarm_device             = false
    rx_sop_threshold                  = "rrm-ewlc-rxsensop-threshold-auto"
    rx_sop_threshold_custom           = -85

    cac_media_stream_acm                               = false
    cac_media_stream_max_bandwidth                     = 5
    media_stream_multicast_direct                      = false
    media_stream_multicast_direct_admission_besteffort = false
    media_stream_video_redirect                        = false
  }

  wireless_rrm_group_mode_map  = { "auto" = "rrm-automatic", "leader" = "rrm-leader", "off" = "rrm-static" }
  wireless_rrm_sensitivity_map = { "low" = "dca-threshold-low", "medium" = "dca-threshold-medium", "high" = "dca-threshold-high" }
  wireless_rrm_txpower_map     = { "auto" = "rrm-automatic", "once" = "rrm-run-once" }
  wireless_rrm_chan_width_map = {
    "20"    = "rf-dca-chan-width-20-mhz"
    "40"    = "rf-dca-chan-width-40-mhz"
    "80"    = "rf-dca-chan-width-80-mhz"
    "160"   = "rf-dca-chan-width-160-mhz"
    "80+80" = "rf-dca-chan-width-8080-mhz"
    "best"  = "rf-dca-chan-width-best"
  }
  wireless_rrm_chan_width_max_map = {
    "WIDTH_20MHz" = "dca-ewlc-chan-width-cap-20-mhz"
    "WIDTH_40Mhz" = "dca-ewlc-chan-width-cap-40-mhz"
    "WIDTH_80Mhz" = "dca-ewlc-chan-width-cap-80-mhz"
    "WIDTH_MAX"   = "dca-ewlc-chan-width-cap-max"
  }

  # YANG defaults of the RRM settings (Cisco-IOS-XE-wireless-rrm-cfg, -rf-cfg and -dot11-cfg,
  # identical in 17.15.1 and 17.18.1). A value equal to its default is sent as null. The 6 GHz
  # factory monitor measurement interval (600) differs from the YANG default (180).
  wireless_rrm_yang_defaults = {
    group_mode                 = "rrm-automatic"
    channel_dca_anchor_time    = 0
    channel_dca_interval       = 0
    channel_dca_sensitivity    = "dca-threshold-medium"
    channel_dca_chan_width_max = "dca-ewlc-chan-width-cap-40-mhz"
    channel_load               = false
    channel_noise              = true
    txpower_mode               = "rrm-automatic"
    coverage                   = true
    monitor_measurement        = 180
    channel_foreign            = true
    channel_chan_width         = "rf-dca-chan-width-best"
    channel_zero_wait_dfs      = false
    tx_power_max               = 30
    tx_power_min               = -10
    rrm_tpc_tpcv1_chan_aware   = false
    rrm_channel_cleanair_event = false
  }
  # Attributes of iosxe_wireless_rrm; the resource exists while any of them is set.
  wireless_rrm_attributes = ["channel_dca_anchor_time", "channel_dca_interval", "channel_dca_sensitivity", "channel_dca_chan_width_max", "channel_load", "channel_noise", "txpower_mode", "coverage", "monitor_measurement"]

  wireless_dot11_bands = flatten([
    for device in local.devices : [
      for b in try(local.device_config[device.name].wireless.dot11_bands, []) : {
        key    = format("%s/%s", device.name, b.band)
        device = device.name
        band   = b.band
        # CleanAir per-type values (explicit-set rule): when a list is present, every
        # type valid on the band is true if listed and false if not; when it is
        # absent, every type stays null. Values equal to the default are sent as null.
        cleanair_device = {
          for t in local.wireless_dot11_cleanair_types[b.band] : replace(t, "-", "_") => (
            try(b.cleanair_devices, null) == null ? null : contains(b.cleanair_devices, t) == (t != "ble-beacon") ? null : contains(b.cleanair_devices, t)
          )
        }
        cleanair_alarm_device = {
          for t in local.wireless_dot11_cleanair_types[b.band] : replace(t, "-", "_") => (
            try(b.cleanair_alarm_devices, null) == null ? null : contains(b.cleanair_alarm_devices, t) ? true : null
          )
        }
        # RRM values in the provider's form (null when unset). rrm_channel is an explicit set
        # for 2.4 and 5 GHz: when present, each input (load, foreign, noise) is on if listed
        # and off if not. The CLI has no rrm channel inputs on 6 GHz, so it is ignored there:
        # load and noise are set to null on 6 GHz below, and foreign is set on the default
        # RF profile, which has no 6 GHz entry.
        rrm = {
          group_mode                 = try(local.wireless_rrm_group_mode_map[b.rrm_group_mode], null)
          channel_dca_anchor_time    = try(b.rrm_channel_dca_anchor_time, null)
          channel_dca_interval       = try(b.rrm_channel_dca_interval, null)
          channel_dca_sensitivity    = try(local.wireless_rrm_sensitivity_map[b.rrm_channel_dca_sensitivity], null)
          channel_dca_chan_width_max = try(local.wireless_rrm_chan_width_max_map[b.rrm_channel_dca_chan_width_max], null)
          channel_load               = try(b.rrm_channel, null) == null || b.band == "6ghz" ? null : contains(b.rrm_channel, "load")
          channel_noise              = try(b.rrm_channel, null) == null || b.band == "6ghz" ? null : contains(b.rrm_channel, "noise")
          txpower_mode               = try(local.wireless_rrm_txpower_map[b.rrm_txpower], null)
          coverage                   = try(b.rrm_coverage, null)
          monitor_measurement        = try(b.rrm_monitor_measurement, null)
          channel_foreign            = try(b.rrm_channel, null) == null ? null : contains(b.rrm_channel, "foreign")
          channel_chan_width         = try(local.wireless_rrm_chan_width_map[tostring(b.rrm_channel_dca_chan_width)], null)
          channel_zero_wait_dfs      = try(b.rrm_channel_zero_wait_dfs, null)
          tx_power_max               = try(b.rrm_txpower_max, null)
          tx_power_min               = try(b.rrm_txpower_min, null)
          rrm_tpc_tpcv1_chan_aware   = try(b.rrm_tpc_tpcv1_chan_aware, null)
          rrm_channel_cleanair_event = try(b.rrm_channel_cleanair_event, null)
        }
        b = b
      }
    ]
  ])

  # The RRM values with those equal to the YANG default replaced by null.
  wireless_rrm_send = {
    for e in local.wireless_dot11_bands : e.key => {
      for k, v in e.rrm : k => v == local.wireless_rrm_yang_defaults[k] ? null : v
    }
  }
}

resource "iosxe_wireless_dot11_band" "wireless_dot11_band" {
  for_each = { for e in local.wireless_dot11_bands : e.key => e }
  device   = each.value.device
  band     = local.wireless_dot11_band_map[each.value.band]

  edca_parameters                   = try(local.wireless_dot11_edca_map[each.value.b.edca_parameters], null) == local.wireless_dot11_yang_defaults.edca_parameters ? null : try(local.wireless_dot11_edca_map[each.value.b.edca_parameters], null)
  edca_parameters_client_load_based = try(each.value.b.edca_parameters_client_load_based, null) == local.wireless_dot11_yang_defaults.edca_parameters_client_load_based ? null : try(each.value.b.edca_parameters_client_load_based, null)
  cac_voice_acm                     = try(each.value.b.cac_voice_acm, null) == local.wireless_dot11_yang_defaults.cac_voice_acm ? null : try(each.value.b.cac_voice_acm, null)
  cac_voice_max_bandwidth           = try(each.value.b.cac_voice_max_bandwidth, null) == local.wireless_dot11_yang_defaults.cac_voice_max_bandwidth ? null : try(each.value.b.cac_voice_max_bandwidth, null)
  cac_voice_sip                     = try(each.value.b.cac_voice_sip, null) == local.wireless_dot11_yang_defaults.cac_voice_sip ? null : try(each.value.b.cac_voice_sip, null)
  tsm                               = try(each.value.b.tsm, null) == local.wireless_dot11_yang_defaults.tsm ? null : try(each.value.b.tsm, null)
  dtpc                              = try(each.value.b.dtpc, null) == local.wireless_dot11_yang_defaults.dtpc ? null : try(each.value.b.dtpc, null)
  cleanair_device                   = try(each.value.b.cleanair_device, null) == local.wireless_dot11_yang_defaults.cleanair_device ? null : try(each.value.b.cleanair_device, null)
  cleanair_alarm_air_quality        = try(each.value.b.cleanair_alarm_air_quality, null) == local.wireless_dot11_yang_defaults.cleanair_alarm_air_quality ? null : try(each.value.b.cleanair_alarm_air_quality, null)
  cleanair_alarm_device             = try(each.value.b.cleanair_alarm_device, null) == local.wireless_dot11_yang_defaults.cleanair_alarm_device ? null : try(each.value.b.cleanair_alarm_device, null)

  cac_media_stream_acm                               = try(each.value.b.cac_media_stream_acm, null) == local.wireless_dot11_yang_defaults.cac_media_stream_acm ? null : try(each.value.b.cac_media_stream_acm, null)
  cac_media_stream_max_bandwidth                     = try(each.value.b.cac_media_stream_max_bandwidth, null) == local.wireless_dot11_yang_defaults.cac_media_stream_max_bandwidth ? null : try(each.value.b.cac_media_stream_max_bandwidth, null)
  media_stream_multicast_direct                      = try(each.value.b.media_stream_multicast_direct, null) == local.wireless_dot11_yang_defaults.media_stream_multicast_direct ? null : try(each.value.b.media_stream_multicast_direct, null)
  media_stream_multicast_direct_admission_besteffort = try(each.value.b.media_stream_multicast_direct_admission_besteffort, null) == local.wireless_dot11_yang_defaults.media_stream_multicast_direct_admission_besteffort ? null : try(each.value.b.media_stream_multicast_direct_admission_besteffort, null)
  media_stream_video_redirect                        = try(each.value.b.media_stream_video_redirect, null) == local.wireless_dot11_yang_defaults.media_stream_video_redirect ? null : try(each.value.b.media_stream_video_redirect, null)

  rrm_tpc_tpcv1_chan_aware   = local.wireless_rrm_send[each.key].rrm_tpc_tpcv1_chan_aware
  rrm_channel_cleanair_event = local.wireless_rrm_send[each.key].rrm_channel_cleanair_event

  cleanair_device_ble_beacon         = try(each.value.cleanair_device["ble_beacon"], null)
  cleanair_alarm_device_ble_beacon   = try(each.value.cleanair_alarm_device["ble_beacon"], null)
  cleanair_device_bt_discovery       = try(each.value.cleanair_device["bt_discovery"], null)
  cleanair_alarm_device_bt_discovery = try(each.value.cleanair_alarm_device["bt_discovery"], null)
  cleanair_device_bt_link            = try(each.value.cleanair_device["bt_link"], null)
  cleanair_alarm_device_bt_link      = try(each.value.cleanair_alarm_device["bt_link"], null)
  cleanair_device_canopy             = try(each.value.cleanair_device["canopy"], null)
  cleanair_alarm_device_canopy       = try(each.value.cleanair_alarm_device["canopy"], null)
  cleanair_device_cont_tx            = try(each.value.cleanair_device["cont_tx"], null)
  cleanair_alarm_device_cont_tx      = try(each.value.cleanair_alarm_device["cont_tx"], null)
  cleanair_device_dect_like          = try(each.value.cleanair_device["dect_like"], null)
  cleanair_alarm_device_dect_like    = try(each.value.cleanair_alarm_device["dect_like"], null)
  cleanair_device_fh                 = try(each.value.cleanair_device["fh"], null)
  cleanair_alarm_device_fh           = try(each.value.cleanair_alarm_device["fh"], null)
  cleanair_device_inv                = try(each.value.cleanair_device["inv"], null)
  cleanair_alarm_device_inv          = try(each.value.cleanair_alarm_device["inv"], null)
  cleanair_device_jammer             = try(each.value.cleanair_device["jammer"], null)
  cleanair_alarm_device_jammer       = try(each.value.cleanair_alarm_device["jammer"], null)
  cleanair_device_mw_oven            = try(each.value.cleanair_device["mw_oven"], null)
  cleanair_alarm_device_mw_oven      = try(each.value.cleanair_alarm_device["mw_oven"], null)
  cleanair_device_nonstd             = try(each.value.cleanair_device["nonstd"], null)
  cleanair_alarm_device_nonstd       = try(each.value.cleanair_alarm_device["nonstd"], null)
  cleanair_device_si_fhss            = try(each.value.cleanair_device["si_fhss"], null)
  cleanair_alarm_device_si_fhss      = try(each.value.cleanair_alarm_device["si_fhss"], null)
  cleanair_device_superag            = try(each.value.cleanair_device["superag"], null)
  cleanair_alarm_device_superag      = try(each.value.cleanair_alarm_device["superag"], null)
  cleanair_device_tdd_tx             = try(each.value.cleanair_device["tdd_tx"], null)
  cleanair_alarm_device_tdd_tx       = try(each.value.cleanair_alarm_device["tdd_tx"], null)
  cleanair_device_video              = try(each.value.cleanair_device["video"], null)
  cleanair_alarm_device_video        = try(each.value.cleanair_alarm_device["video"], null)
  cleanair_device_wimax_fixed        = try(each.value.cleanair_device["wimax_fixed"], null)
  cleanair_alarm_device_wimax_fixed  = try(each.value.cleanair_alarm_device["wimax_fixed"], null)
  cleanair_device_wimax_mobile       = try(each.value.cleanair_device["wimax_mobile"], null)
  cleanair_alarm_device_wimax_mobile = try(each.value.cleanair_alarm_device["wimax_mobile"], null)
  cleanair_device_xbox               = try(each.value.cleanair_device["xbox"], null)
  cleanair_alarm_device_xbox         = try(each.value.cleanair_alarm_device["xbox"], null)
  cleanair_device_zigbee             = try(each.value.cleanair_device["zigbee"], null)
  cleanair_alarm_device_zigbee       = try(each.value.cleanair_alarm_device["zigbee"], null)

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_rf_profile_default" "wireless_rf_profile_default" {
  for_each = {
    for e in local.wireless_dot11_bands : e.key => e
    if contains(["24ghz", "5ghz"], e.band)
  }
  device = each.value.device
  band   = local.wireless_dot11_band_map[each.value.band]
  name   = local.wireless_dot11_default_rf_name[each.value.band]

  data_rate_1m            = try(local.wireless_rf_rate_map[each.value.b.rate_1m], null) == local.wireless_rf_yang_defaults.data_rate_1m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_1m], null)
  data_rate_2m            = try(local.wireless_rf_rate_map[each.value.b.rate_2m], null) == local.wireless_rf_yang_defaults.data_rate_2m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_2m], null)
  data_rate_5_5m          = try(local.wireless_rf_rate_map[each.value.b.rate_5_5m], null) == local.wireless_rf_yang_defaults.data_rate_5_5m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_5_5m], null)
  data_rate_11m           = try(local.wireless_rf_rate_map[each.value.b.rate_11m], null) == local.wireless_rf_yang_defaults.data_rate_11m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_11m], null)
  data_rate_6m            = try(local.wireless_rf_rate_map[each.value.b.rate_6m], null) == local.wireless_rf_yang_defaults.data_rate_6m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_6m], null)
  data_rate_9m            = try(local.wireless_rf_rate_map[each.value.b.rate_9m], null) == local.wireless_rf_yang_defaults.data_rate_9m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_9m], null)
  data_rate_12m           = try(local.wireless_rf_rate_map[each.value.b.rate_12m], null) == local.wireless_rf_yang_defaults.data_rate_12m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_12m], null)
  data_rate_18m           = try(local.wireless_rf_rate_map[each.value.b.rate_18m], null) == local.wireless_rf_yang_defaults.data_rate_18m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_18m], null)
  data_rate_24m           = try(local.wireless_rf_rate_map[each.value.b.rate_24m], null) == local.wireless_rf_yang_defaults.data_rate_24m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_24m], null)
  data_rate_36m           = try(local.wireless_rf_rate_map[each.value.b.rate_36m], null) == local.wireless_rf_yang_defaults.data_rate_36m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_36m], null)
  data_rate_48m           = try(local.wireless_rf_rate_map[each.value.b.rate_48m], null) == local.wireless_rf_yang_defaults.data_rate_48m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_48m], null)
  data_rate_54m           = try(local.wireless_rf_rate_map[each.value.b.rate_54m], null) == local.wireless_rf_yang_defaults.data_rate_54m ? null : try(local.wireless_rf_rate_map[each.value.b.rate_54m], null)
  rx_sop_threshold        = try("rrm-ewlc-rxsensop-threshold-${each.value.b.rx_sop_threshold}", null) == local.wireless_dot11_yang_defaults.rx_sop_threshold ? null : try("rrm-ewlc-rxsensop-threshold-${each.value.b.rx_sop_threshold}", null)
  rx_sop_threshold_custom = try(each.value.b.rx_sop_threshold_custom, null) == local.wireless_dot11_yang_defaults.rx_sop_threshold_custom ? null : try(each.value.b.rx_sop_threshold_custom, null)

  dca_allowed_channels  = length(try(each.value.b.dca_channels_allowed, [])) == 0 ? null : [for c in each.value.b.dca_channels_allowed : { channel = c }]
  dca_removed_channels  = length(try(each.value.b.dca_channels_excluded, [])) == 0 ? null : [for c in each.value.b.dca_channels_excluded : { channel = c }]
  channel_foreign       = local.wireless_rrm_send[each.key].channel_foreign
  channel_chan_width    = local.wireless_rrm_send[each.key].channel_chan_width
  channel_zero_wait_dfs = local.wireless_rrm_send[each.key].channel_zero_wait_dfs
  tx_power_max          = local.wireless_rrm_send[each.key].tx_power_max
  tx_power_min          = local.wireless_rrm_send[each.key].tx_power_min

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}

# The controller has an RRM entry per band and rejects deleting it; the provider only
# removes the attributes this resource configured. The DCA interval may not exceed the
# FRA interval (iosxe_wireless_apf), so the FRA interval is applied first. Lowering both
# in one apply fails; lower rrm_channel_dca_interval in an apply of its own first.
resource "iosxe_wireless_rrm" "wireless_rrm" {
  for_each = { for e in local.wireless_dot11_bands : e.key => e if anytrue([for k in local.wireless_rrm_attributes : e.rrm[k] != null]) }
  device   = each.value.device
  band     = local.wireless_dot11_band_map[each.value.band]

  channel_dca_anchor_time    = local.wireless_rrm_send[each.key].channel_dca_anchor_time
  channel_dca_interval       = local.wireless_rrm_send[each.key].channel_dca_interval
  channel_dca_sensitivity    = local.wireless_rrm_send[each.key].channel_dca_sensitivity
  channel_dca_chan_width_max = local.wireless_rrm_send[each.key].channel_dca_chan_width_max
  channel_load               = local.wireless_rrm_send[each.key].channel_load
  channel_noise              = local.wireless_rrm_send[each.key].channel_noise
  txpower_mode               = local.wireless_rrm_send[each.key].txpower_mode
  coverage                   = local.wireless_rrm_send[each.key].coverage
  monitor_measurement        = local.wireless_rrm_send[each.key].monitor_measurement

  depends_on = [
    iosxe_wireless_apf.wireless_apf,
    iosxe_cli.cli_pre_9,
  ]
}

resource "iosxe_wireless_rrm_group" "wireless_rrm_group" {
  for_each = { for e in local.wireless_dot11_bands : e.key => e if e.rrm.group_mode != null }
  device   = each.value.device
  band     = local.wireless_dot11_band_map[each.value.band]

  group_mode = local.wireless_rrm_send[each.key].group_mode

  depends_on = [
    iosxe_cli.cli_pre_9,
  ]
}
