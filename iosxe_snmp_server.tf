resource "iosxe_snmp_server" "snmp_server" {
  for_each = { for device in local.devices : device.name => device if try(local.device_config[device.name].snmp_server, null) != null }
  device   = each.value.name

  chassis_id                                         = try(local.device_config[each.value.name].snmp_server.chassis_id, null)
  contact                                            = try(local.device_config[each.value.name].snmp_server.contact, null)
  enable_informs                                     = try(local.device_config[each.value.name].snmp_server.enable_informs, null)
  enable_logging_getop                               = try(local.device_config[each.value.name].snmp_server.enable_logging_getop, null)
  enable_logging_setop                               = try(local.device_config[each.value.name].snmp_server.enable_logging_setop, null)
  enable_traps                                       = try(local.device_config[each.value.name].snmp_server.enable_traps, null)
  enable_traps_auth_framework_sec_violation          = try(local.device_config[each.value.name].snmp_server.traps.auth_framework_sec_violation, null)
  enable_traps_bfd                                   = try(local.device_config[each.value.name].snmp_server.traps.bfd, null)
  enable_traps_bgp                                   = try(local.device_config[each.value.name].snmp_server.traps.bgp, null)
  enable_traps_bgp_cbgp2                             = try(local.device_config[each.value.name].snmp_server.traps.bgp_cbgp2, null)
  enable_traps_bgp_cbgp2_state_changes               = try(local.device_config[each.value.name].snmp_server.traps.bgp_cbgp2_state_changes, null)
  enable_traps_bgp_cbgp2_threshold_prefix            = try(local.device_config[each.value.name].snmp_server.traps.bgp_cbgp2_threshold_prefix, null)
  enable_traps_cbgp2                                 = try(local.device_config[each.value.name].snmp_server.traps.cbgp2, null)
  enable_traps_bridge_newroot                        = try(local.device_config[each.value.name].snmp_server.traps.bridge_newroot, null)
  enable_traps_bridge_topologychange                 = try(local.device_config[each.value.name].snmp_server.traps.bridge_topologychange, null)
  enable_traps_bulkstat_collection                   = try(local.device_config[each.value.name].snmp_server.traps.bulkstat_collection, null)
  enable_traps_bulkstat_transfer                     = try(local.device_config[each.value.name].snmp_server.traps.bulkstat_transfer, null)
  enable_traps_call_home_message_send_fail           = try(local.device_config[each.value.name].snmp_server.traps.call_home_message_send_fail, null)
  enable_traps_call_home_server_fail                 = try(local.device_config[each.value.name].snmp_server.traps.call_home_server_fail, null)
  enable_traps_cef_inconsistency                     = try(local.device_config[each.value.name].snmp_server.traps.cef_inconsistency, null)
  enable_traps_cef_peer_fib_state_change             = try(local.device_config[each.value.name].snmp_server.traps.cef_peer_fib_state_change, null)
  enable_traps_cef_peer_state_change                 = try(local.device_config[each.value.name].snmp_server.traps.cef_peer_state_change, null)
  enable_traps_cef_resource_failure                  = try(local.device_config[each.value.name].snmp_server.traps.cef_resource_failure, null)
  enable_traps_config                                = try(local.device_config[each.value.name].snmp_server.traps.config, null)
  enable_traps_config_copy                           = try(local.device_config[each.value.name].snmp_server.traps.config_copy, null)
  enable_traps_config_ctid                           = try(local.device_config[each.value.name].snmp_server.traps.config_ctid, null)
  enable_traps_cpu_threshold                         = try(local.device_config[each.value.name].snmp_server.traps.cpu_threshold, null)
  enable_traps_dhcp                                  = try(local.device_config[each.value.name].snmp_server.traps.dhcp, null)
  enable_traps_eigrp                                 = try(local.device_config[each.value.name].snmp_server.traps.eigrp, null)
  enable_traps_energywise                            = try(local.device_config[each.value.name].snmp_server.traps.energywise, null)
  enable_traps_entity                                = try(local.device_config[each.value.name].snmp_server.traps.entity, null)
  enable_traps_entity_diag_boot_up_fail              = try(local.device_config[each.value.name].snmp_server.traps.entity_diag_boot_up_fail, null)
  enable_traps_entity_diag_hm_test_recover           = try(local.device_config[each.value.name].snmp_server.traps.entity_diag_hm_test_recover, null)
  enable_traps_entity_diag_hm_thresh_reached         = try(local.device_config[each.value.name].snmp_server.traps.entity_diag_hm_thresh_reached, null)
  enable_traps_entity_diag_scheduled_test_fail       = try(local.device_config[each.value.name].snmp_server.traps.entity_diag_scheduled_test_fail, null)
  enable_traps_entity_perf_throughput_notif          = try(local.device_config[each.value.name].snmp_server.traps.entity_perf_throughput_notif, null)
  enable_traps_envmon                                = try(local.device_config[each.value.name].snmp_server.traps.envmon, null)
  enable_traps_errdisable                            = try(local.device_config[each.value.name].snmp_server.traps.errdisable, null)
  enable_traps_event_manager                         = try(local.device_config[each.value.name].snmp_server.traps.event_manager, null)
  enable_traps_fast_reroute_protected                = try(local.device_config[each.value.name].snmp_server.traps.fast_reroute_protected, null)
  enable_traps_flash_insertion                       = try(local.device_config[each.value.name].snmp_server.traps.flash_insertion, null)
  enable_traps_flash_lowspace                        = try(local.device_config[each.value.name].snmp_server.traps.flash_lowspace, null)
  enable_traps_flash_removal                         = try(local.device_config[each.value.name].snmp_server.traps.flash_removal, null)
  enable_traps_flowmon                               = try(local.device_config[each.value.name].snmp_server.traps.flowmon, null)
  enable_traps_fru_ctrl                              = try(local.device_config[each.value.name].snmp_server.traps.fru_ctrl, null)
  enable_traps_hsrp                                  = try(local.device_config[each.value.name].snmp_server.traps.hsrp, null)
  enable_traps_ike_policy_add                        = try(local.device_config[each.value.name].snmp_server.traps.ike_policy_add, null)
  enable_traps_ike_policy_delete                     = try(local.device_config[each.value.name].snmp_server.traps.ike_policy_delete, null)
  enable_traps_ike_tunnel_start                      = try(local.device_config[each.value.name].snmp_server.traps.ike_tunnel_start, null)
  enable_traps_ike_tunnel_stop                       = try(local.device_config[each.value.name].snmp_server.traps.ike_tunnel_stop, null)
  enable_traps_ipmulticast                           = try(local.device_config[each.value.name].snmp_server.traps.ip_multicast, null)
  enable_traps_ipsec_cryptomap_add                   = try(local.device_config[each.value.name].snmp_server.traps.ipsec_cryptomap_add, null)
  enable_traps_ipsec_cryptomap_attach                = try(local.device_config[each.value.name].snmp_server.traps.ipsec_cryptomap_attach, null)
  enable_traps_ipsec_cryptomap_delete                = try(local.device_config[each.value.name].snmp_server.traps.ipsec_cryptomap_delete, null)
  enable_traps_ipsec_cryptomap_detach                = try(local.device_config[each.value.name].snmp_server.traps.ipsec_cryptomap_detach, null)
  enable_traps_ipsec_too_many_sas                    = try(local.device_config[each.value.name].snmp_server.traps.ipsec_too_many_sas, null)
  enable_traps_ipsec_tunnel_start                    = try(local.device_config[each.value.name].snmp_server.traps.ipsec_tunnel_start, null)
  enable_traps_ipsec_tunnel_stop                     = try(local.device_config[each.value.name].snmp_server.traps.ipsec_tunnel_stop, null)
  enable_traps_ipsla                                 = try(local.device_config[each.value.name].snmp_server.traps.ipsla, null)
  enable_traps_isis                                  = try(local.device_config[each.value.name].snmp_server.traps.isis, null)
  enable_traps_license                               = try(local.device_config[each.value.name].snmp_server.traps.license, null)
  enable_traps_local_auth                            = try(local.device_config[each.value.name].snmp_server.traps.local_auth, null)
  enable_traps_mac_notification_change               = try(local.device_config[each.value.name].snmp_server.traps.mac_notification_change, null)
  enable_traps_mac_notification_move                 = try(local.device_config[each.value.name].snmp_server.traps.mac_notification_move, null)
  enable_traps_mac_notification_threshold            = try(local.device_config[each.value.name].snmp_server.traps.mac_notification_threshold, null)
  enable_traps_memory_bufferpeak                     = try(local.device_config[each.value.name].snmp_server.traps.memory_bufferpeak, null)
  enable_traps_mpls_ldp                              = try(local.device_config[each.value.name].snmp_server.traps.mpls_ldp, null)
  enable_traps_mpls_rfc_ldp                          = try(local.device_config[each.value.name].snmp_server.traps.mpls_rfc_ldp, null)
  enable_traps_mpls_traffic_eng                      = try(local.device_config[each.value.name].snmp_server.traps.mpls_traffic_eng, null)
  enable_traps_mpls_vpn                              = try(local.device_config[each.value.name].snmp_server.traps.mpls_vpn, null)
  enable_traps_msdp                                  = try(local.device_config[each.value.name].snmp_server.traps.msdp, null)
  enable_traps_nhrp_nhc                              = try(local.device_config[each.value.name].snmp_server.traps.nhrp_nhc, null)
  enable_traps_nhrp_nhp                              = try(local.device_config[each.value.name].snmp_server.traps.nhrp_nhp, null)
  enable_traps_nhrp_nhs                              = try(local.device_config[each.value.name].snmp_server.traps.nhrp_nhs, null)
  enable_traps_nhrp_quota_exceeded                   = try(local.device_config[each.value.name].snmp_server.traps.nhrp_quota_exceeded, null)
  enable_traps_ospf_config_errors                    = try(local.device_config[each.value.name].snmp_server.traps.ospf_config_errors, null)
  enable_traps_ospf_config_lsa                       = try(local.device_config[each.value.name].snmp_server.traps.ospf_config_lsa, null)
  enable_traps_ospf_config_retransmit                = try(local.device_config[each.value.name].snmp_server.traps.ospf_config_retransmit, null)
  enable_traps_ospf_config_state_change              = try(local.device_config[each.value.name].snmp_server.traps.ospf_config_state_change, null)
  enable_traps_ospf_errors_enable                    = try(local.device_config[each.value.name].snmp_server.traps.ospf_errors_enable, null)
  enable_traps_ospf_lsa_enable                       = try(local.device_config[each.value.name].snmp_server.traps.ospf_lsa_enable, null)
  enable_traps_ospf_nssa_trans_change                = try(local.device_config[each.value.name].snmp_server.traps.ospf_nssa_trans_change, null)
  enable_traps_ospf_retransmit_enable                = try(local.device_config[each.value.name].snmp_server.traps.ospf_retransmit_enable, null)
  enable_traps_ospf_shamlink_interface               = try(local.device_config[each.value.name].snmp_server.traps.ospf_shamlink_interface, null)
  enable_traps_ospf_shamlink_neighbor                = try(local.device_config[each.value.name].snmp_server.traps.ospf_shamlink_neighbor, null)
  enable_traps_ospfv3_config_errors                  = try(local.device_config[each.value.name].snmp_server.traps.ospfv3_config_errors, null)
  enable_traps_ospfv3_config_state_change            = try(local.device_config[each.value.name].snmp_server.traps.ospfv3_config_state_change, null)
  enable_traps_ospfv3_errors                         = try(local.device_config[each.value.name].snmp_server.traps.ospfv3_errors_legacy, null)
  enable_traps_ospfv3_state_change                   = try(local.device_config[each.value.name].snmp_server.traps.ospfv3_state_change_legacy, null)
  enable_traps_pim_invalid_pim_message               = try(local.device_config[each.value.name].snmp_server.traps.pim_invalid_pim_message, null)
  enable_traps_pim_neighbor_change                   = try(local.device_config[each.value.name].snmp_server.traps.pim_neighbor_change, null)
  enable_traps_pim_rp_mapping_change                 = try(local.device_config[each.value.name].snmp_server.traps.pim_rp_mapping_change, null)
  enable_traps_port_security                         = try(local.device_config[each.value.name].snmp_server.traps.port_security, null)
  enable_traps_power_ethernet_group                  = try(local.device_config[each.value.name].snmp_server.traps.power_ethernet_group, null)
  enable_traps_power_ethernet_police                 = try(local.device_config[each.value.name].snmp_server.traps.power_ethernet_police, null)
  enable_traps_pw_vc                                 = try(local.device_config[each.value.name].snmp_server.traps.pw_vc, null)
  enable_traps_rep                                   = try(local.device_config[each.value.name].snmp_server.traps.rep, null)
  enable_traps_rf                                    = try(local.device_config[each.value.name].snmp_server.traps.rf, null)
  enable_traps_smart_license                         = try(local.device_config[each.value.name].snmp_server.traps.smart_license, null)
  enable_traps_snmp_authentication                   = try(local.device_config[each.value.name].snmp_server.traps.snmp_authentication, null)
  enable_traps_snmp_coldstart                        = try(local.device_config[each.value.name].snmp_server.traps.snmp_coldstart, null)
  enable_traps_snmp_linkdown                         = try(local.device_config[each.value.name].snmp_server.traps.snmp_linkdown, null)
  enable_traps_snmp_linkup                           = try(local.device_config[each.value.name].snmp_server.traps.snmp_linkup, null)
  enable_traps_snmp_warmstart                        = try(local.device_config[each.value.name].snmp_server.traps.snmp_warmstart, null)
  enable_traps_stackwise                             = try(local.device_config[each.value.name].snmp_server.traps.stackwise, null)
  enable_traps_stpx_inconsistency                    = try(local.device_config[each.value.name].snmp_server.traps.stpx_inconsistency, null)
  enable_traps_stpx_loop_inconsistency               = try(local.device_config[each.value.name].snmp_server.traps.stpx_loop_inconsistency, null)
  enable_traps_stpx_root_inconsistency               = try(local.device_config[each.value.name].snmp_server.traps.stpx_root_inconsistency, null)
  enable_traps_syslog                                = try(local.device_config[each.value.name].snmp_server.traps.syslog, null)
  enable_traps_transceiver_all                       = try(local.device_config[each.value.name].snmp_server.traps.transceiver_all, null)
  enable_traps_tty                                   = try(local.device_config[each.value.name].snmp_server.traps.tty, null)
  enable_traps_udld_link_fail_rpt                    = try(local.device_config[each.value.name].snmp_server.traps.udld_link_fail_rpt, null)
  enable_traps_udld_status_change                    = try(local.device_config[each.value.name].snmp_server.traps.udld_status_change, null)
  enable_traps_vlan_membership                       = try(local.device_config[each.value.name].snmp_server.traps.vlan_membership, null)
  enable_traps_vlancreate                            = try(local.device_config[each.value.name].snmp_server.traps.vlancreate, null)
  enable_traps_vlandelete                            = try(local.device_config[each.value.name].snmp_server.traps.vlandelete, null)
  enable_traps_vrfmib_vnet_trunk_down                = try(local.device_config[each.value.name].snmp_server.traps.vrfmib_vnet_trunk_down, null)
  enable_traps_vrfmib_vnet_trunk_up                  = try(local.device_config[each.value.name].snmp_server.traps.vrfmib_vnet_trunk_up, null)
  enable_traps_vrfmib_vrf_down                       = try(local.device_config[each.value.name].snmp_server.traps.vrfmib_vrf_down, null)
  enable_traps_vrfmib_vrf_up                         = try(local.device_config[each.value.name].snmp_server.traps.vrfmib_vrf_up, null)
  enable_traps_vtp                                   = try(local.device_config[each.value.name].snmp_server.traps.vtp, null)
  enable_traps_aaa_server                            = try(local.device_config[each.value.name].snmp_server.traps.aaa_server, null)
  enable_traps_adslline                              = try(local.device_config[each.value.name].snmp_server.traps.adslline, null)
  enable_traps_alarm_type                            = try(local.device_config[each.value.name].snmp_server.traps.alarm_type, null)
  enable_traps_casa                                  = try(local.device_config[each.value.name].snmp_server.traps.casa, null)
  enable_traps_cnpd                                  = try(local.device_config[each.value.name].snmp_server.traps.cnpd, null)
  enable_traps_dial                                  = try(local.device_config[each.value.name].snmp_server.traps.dial, null)
  enable_traps_dlsw                                  = try(local.device_config[each.value.name].snmp_server.traps.dlsw, null)
  enable_traps_ds1                                   = try(local.device_config[each.value.name].snmp_server.traps.ds1, null)
  enable_traps_dsp_card_status                       = try(local.device_config[each.value.name].snmp_server.traps.dsp_card_status, null)
  enable_traps_dsp_oper_state                        = try(local.device_config[each.value.name].snmp_server.traps.dsp_oper_state, null)
  enable_traps_ether_oam                             = try(local.device_config[each.value.name].snmp_server.traps.ether_oam, null)
  enable_traps_ethernet_cfm_alarm                    = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_alarm, null)
  enable_traps_ethernet_cfm_cc_config                = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_cc_config, null)
  enable_traps_ethernet_cfm_cc_cross_connect         = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_cc_cross_connect, null)
  enable_traps_ethernet_cfm_cc_loop                  = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_cc_loop, null)
  enable_traps_ethernet_cfm_cc_mep_down              = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_cc_mep_down, null)
  enable_traps_ethernet_cfm_cc_mep_up                = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_cc_mep_up, null)
  enable_traps_ethernet_cfm_crosscheck_mep_missing   = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_crosscheck_mep_missing, null)
  enable_traps_ethernet_cfm_crosscheck_mep_unknown   = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_crosscheck_mep_unknown, null)
  enable_traps_ethernet_cfm_crosscheck_service_up    = try(local.device_config[each.value.name].snmp_server.traps.ethernet_cfm_crosscheck_service_up, null)
  enable_traps_ethernet_evc_create                   = try(local.device_config[each.value.name].snmp_server.traps.ethernet_evc_create, null)
  enable_traps_ethernet_evc_delete                   = try(local.device_config[each.value.name].snmp_server.traps.ethernet_evc_delete, null)
  enable_traps_ethernet_evc_status                   = try(local.device_config[each.value.name].snmp_server.traps.ethernet_evc_status, null)
  enable_traps_firewall_serverstatus                 = try(local.device_config[each.value.name].snmp_server.traps.firewall_serverstatus, null)
  enable_traps_frame_relay_config_bundle_mismatch    = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_config_bundle_mismatch, null)
  enable_traps_frame_relay_config_only               = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_config_only, null)
  enable_traps_frame_relay_config_subif_configs      = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_config_subif_configs, null)
  enable_traps_frame_relay_multilink_bundle_mismatch = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_multilink_bundle_mismatch, null)
  enable_traps_frame_relay_subif_count               = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_subif_count, null)
  enable_traps_frame_relay_subif_interval            = try(local.device_config[each.value.name].snmp_server.traps.frame_relay_subif_interval, null)
  enable_traps_ip_local_pool                         = try(local.device_config[each.value.name].snmp_server.traps.ip_local_pool, null)
  enable_traps_isdn_call_information                 = try(local.device_config[each.value.name].snmp_server.traps.isdn_call_information, null)
  enable_traps_isdn_chan_not_avail                   = try(local.device_config[each.value.name].snmp_server.traps.isdn_chan_not_avail, null)
  enable_traps_isdn_ietf                             = try(local.device_config[each.value.name].snmp_server.traps.isdn_ietf, null)
  enable_traps_isdn_layer2                           = try(local.device_config[each.value.name].snmp_server.traps.isdn_layer2, null)
  enable_traps_l2tun_pseudowire_status               = try(local.device_config[each.value.name].snmp_server.traps.l2tun_pseudowire_status, null)
  enable_traps_l2tun_session                         = try(local.device_config[each.value.name].snmp_server.traps.l2tun_session, null)
  enable_traps_l2tun_tunnel                          = try(local.device_config[each.value.name].snmp_server.traps.l2tun_tunnel, null)
  enable_traps_lisp                                  = try(local.device_config[each.value.name].snmp_server.traps.lisp, null)
  enable_traps_mpls                                  = try(local.device_config[each.value.name].snmp_server.traps.mpls, null)
  enable_traps_mpls_rfc                              = try(local.device_config[each.value.name].snmp_server.traps.mpls_rfc, null)
  enable_traps_mvpn                                  = try(local.device_config[each.value.name].snmp_server.traps.mvpn, null)
  enable_traps_pfr                                   = try(local.device_config[each.value.name].snmp_server.traps.pfr, null)
  enable_traps_pimstdmib_interface_election          = try(local.device_config[each.value.name].snmp_server.traps.pimstdmib_interface_election, null)
  enable_traps_pimstdmib_invalid_join_prune          = try(local.device_config[each.value.name].snmp_server.traps.pimstdmib_invalid_join_prune, null)
  enable_traps_pimstdmib_invalid_register            = try(local.device_config[each.value.name].snmp_server.traps.pimstdmib_invalid_register, null)
  enable_traps_pimstdmib_neighbor_loss               = try(local.device_config[each.value.name].snmp_server.traps.pimstdmib_neighbor_loss, null)
  enable_traps_pimstdmib_rp_mapping_change           = try(local.device_config[each.value.name].snmp_server.traps.pimstdmib_rp_mapping_change, null)
  enable_traps_pki                                   = try(local.device_config[each.value.name].snmp_server.traps.pki, null)
  enable_traps_pppoe                                 = try(local.device_config[each.value.name].snmp_server.traps.pppoe, null)
  enable_traps_resource_policy                       = try(local.device_config[each.value.name].snmp_server.traps.resource_policy, null)
  enable_traps_rsvp                                  = try(local.device_config[each.value.name].snmp_server.traps.rsvp, null)
  enable_traps_sonet                                 = try(local.device_config[each.value.name].snmp_server.traps.sonet, null)
  enable_traps_srp                                   = try(local.device_config[each.value.name].snmp_server.traps.srp, null)
  enable_traps_vdsl2line                             = try(local.device_config[each.value.name].snmp_server.traps.vdsl2line, null)
  enable_traps_voice                                 = try(local.device_config[each.value.name].snmp_server.traps.voice, null)
  enable_traps_vrrp                                  = try(local.device_config[each.value.name].snmp_server.traps.vrrp, null)
  enable_traps_entity_qfp_mem_res_thresh             = try(local.device_config[each.value.name].snmp_server.traps.entity_qfp_mem_res_thresh, null)
  enable_traps_entity_qfp_throughput_notif           = try(local.device_config[each.value.name].snmp_server.traps.entity_qfp_throughput_notif, null)
  enable_traps_entity_sensor                         = try(local.device_config[each.value.name].snmp_server.traps.entity_sensor, null)
  enable_traps_entity_state                          = try(local.device_config[each.value.name].snmp_server.traps.entity_state, null)
  ifindex_persist                                    = try(local.device_config[each.value.name].snmp_server.ifindex_persist, null)
  location                                           = try(local.device_config[each.value.name].snmp_server.location, null)
  packetsize                                         = try(local.device_config[each.value.name].snmp_server.packet_size, null)
  queue_length                                       = try(local.device_config[each.value.name].snmp_server.queue_length, null)
  source_interface_informs_forty_gigabit_ethernet    = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "FortyGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_gigabit_ethernet          = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "GigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_hundred_gig_e             = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "HundredGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_loopback                  = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "Loopback" ? try(local.device_config[each.value.name].snmp_server.source_interface_informs_id, null) : null
  source_interface_informs_port_channel              = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "PortChannel" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_port_channel_subinterface = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "PortChannelSubinterface" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_ten_gigabit_ethernet      = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "TenGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_informs_id, "$string "), null) : null
  source_interface_informs_vlan                      = try(local.device_config[each.value.name].snmp_server.source_interface_informs_type, null) == "Vlan" ? try(local.device_config[each.value.name].snmp_server.source_interface_informs_id, null) : null
  source_interface_traps_forty_gigabit_ethernet      = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "FortyGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_gigabit_ethernet            = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "GigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_hundred_gig_e               = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "HundredGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_loopback                    = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "Loopback" ? try(local.device_config[each.value.name].snmp_server.source_interface_traps_id, null) : null
  source_interface_traps_port_channel                = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "PortChannel" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_port_channel_subinterface   = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "PortChannelSubinterface" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_ten_gigabit_ethernet        = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "TenGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.source_interface_traps_id, "$string "), null) : null
  source_interface_traps_vlan                        = try(local.device_config[each.value.name].snmp_server.source_interface_traps_type, null) == "Vlan" ? try(local.device_config[each.value.name].snmp_server.source_interface_traps_id, null) : null
  system_shutdown                                    = try(local.device_config[each.value.name].snmp_server.system_shutdown, null)
  trap_source_forty_gigabit_ethernet                 = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "FortyGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_gigabit_ethernet                       = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "GigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_hundred_gig_e                          = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "HundredGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_loopback                               = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "Loopback" ? try(local.device_config[each.value.name].snmp_server.trap_source_id, null) : null
  trap_source_port_channel                           = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "PortChannel" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_port_channel_subinterface              = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "PortChannelSubinterface" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_ten_gigabit_ethernet                   = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "TenGigabitEthernet" ? try(trimprefix(local.device_config[each.value.name].snmp_server.trap_source_id, "$string "), null) : null
  trap_source_vlan                                   = try(local.device_config[each.value.name].snmp_server.trap_source_type, null) == "Vlan" ? try(local.device_config[each.value.name].snmp_server.trap_source_id, null) : null
  contexts = try(length(local.device_config[each.value.name].snmp_server.contexts) == 0, true) ? null : [for context in local.device_config[each.value.name].snmp_server.contexts : {
    name = context
  }]
  hosts = try(length([for host in local.device_config[each.value.name].snmp_server.hosts : host if try(host.vrf, null) == null]) == 0, true) ? null : [for host in local.device_config[each.value.name].snmp_server.hosts : {
    ip_address        = try(host.ip, null)
    community_or_user = try(host.user, host.community, null)
    encryption        = try(host.encryption, null)
    version           = try(host.version, null)
    security_level    = try(host.security_level, null)
  } if try(host.vrf, null) == null]
  vrf_hosts = try(length([for host in local.device_config[each.value.name].snmp_server.hosts : host if try(host.vrf, null) != null]) == 0, true) ? null : [for host in local.device_config[each.value.name].snmp_server.hosts : {
    ip_address        = try(host.ip, null)
    vrf               = try(host.vrf, null)
    community_or_user = try(host.user, host.community, null)
    encryption        = try(host.encryption, null)
    version           = try(host.version, null)
    security_level    = try(host.security_level, null)
  } if try(host.vrf, null) != null]
  snmp_communities = try(length(local.device_config[each.value.name].snmp_server.snmp_communities) == 0, true) ? null : [for e in local.device_config[each.value.name].snmp_server.snmp_communities : {
    name             = try(e.name, null)
    access_list_name = try(e.ipv4_acl, null)
    ipv6             = try(e.ipv6_acl, null)
    permission       = try(e.permission, null)
    view             = try(e.view, null)
  }]
  views = try(length(local.device_config[each.value.name].snmp_server.views) == 0, true) ? null : [for e in local.device_config[each.value.name].snmp_server.views : {
    name    = try(e.name, null)
    mib     = try(e.mib, null)
    inc_exl = try(e.scope, null)
  }]
  groups = try(length(local.device_config[each.value.name].snmp_server.groups) == 0, true) ? null : [for group in local.device_config[each.value.name].snmp_server.groups : {
    name = group.name
    v3_security = length([for e in try(group.v3_security_levels, []) : e if try(e.context_node, null) == null]) == 0 ? null : [for e in try(group.v3_security_levels, []) : {
      security_level      = try(e.security_level, null)
      match_node          = try(e.match_node, null)
      read_node           = try(e.read_node, null)
      write_node          = try(e.write_node, null)
      notify_node         = try(e.notify_node, null)
      access_ipv6_acl     = try(e.access_ipv6_acl, null)
      access_standard_acl = try(e.access_standard_acl, null)
      access_acl_name     = try(e.access_acl_name, null)
    } if try(e.context_node, null) == null]
    v3_security_context = length([for e in try(group.v3_security_levels, []) : e if try(e.context_node, null) != null]) == 0 ? null : [for e in try(group.v3_security_levels, []) : {
      security_level      = try(e.security_level, null)
      context             = e.context_node
      match_node          = try(e.match_node, null)
      read_node           = try(e.read_node, null)
      write_node          = try(e.write_node, null)
      notify_node         = try(e.notify_node, null)
      access_ipv6_acl     = try(e.access_ipv6_acl, null)
      access_standard_acl = try(e.access_standard_acl, null)
      access_acl_name     = try(e.access_acl_name, null)
    } if try(e.context_node, null) != null]
  }]
  users = try(length(local.device_config[each.value.name].snmp_server.users) == 0, true) ? null : [for user in local.device_config[each.value.name].snmp_server.users : {
    username = try(user.name, null)
    grpname  = try(user.group, null)

    # Authentication settings
    v3_auth_algorithm = try(contains(["md5", "sha"], user.v3_authentication.algorithm) ? user.v3_authentication.algorithm : null, null)
    v3_auth_sha2      = try(startswith(user.v3_authentication.algorithm, "sha-2-") ? replace(user.v3_authentication.algorithm, "sha-2-", "") : null, null)
    v3_auth_password  = try(user.v3_authentication.password, null)

    # Authentication access settings
    v3_auth_access_ipv6_acl     = try(user.v3_authentication.access.ipv6_acl, null)
    v3_auth_access_standard_acl = try(user.v3_authentication.access.standard_acl, null)
    v3_auth_access_acl_name     = try(user.v3_authentication.access.acl_name, null)

    # AES privacy settings
    v3_auth_priv_aes_algorithm = try(user.v3_authentication.privacy.aes.enable ? user.v3_authentication.privacy.aes.algorithm : null, null)
    v3_auth_priv_aes_password  = try(user.v3_authentication.privacy.aes.enable ? user.v3_authentication.privacy.aes.password : null, null)

    # AES access settings
    v3_auth_priv_aes_access_ipv6_acl     = try(user.v3_authentication.privacy.aes.enable ? user.v3_authentication.privacy.aes.access.ipv6_acl : null, null)
    v3_auth_priv_aes_access_standard_acl = try(user.v3_authentication.privacy.aes.enable ? user.v3_authentication.privacy.aes.access.standard_acl : null, null)
    v3_auth_priv_aes_access_acl_name     = try(user.v3_authentication.privacy.aes.enable ? user.v3_authentication.privacy.aes.access.acl_name : null, null)

    # DES privacy settings
    v3_auth_priv_des_password = try(user.v3_authentication.privacy.des.enable ? user.v3_authentication.privacy.des.password : null, null)

    # DES access settings
    v3_auth_priv_des_access_ipv6_acl     = try(user.v3_authentication.privacy.des.enable ? user.v3_authentication.privacy.des.access.ipv6_acl : null, null)
    v3_auth_priv_des_access_standard_acl = try(user.v3_authentication.privacy.des.enable ? user.v3_authentication.privacy.des.access.standard_acl : null, null)
    v3_auth_priv_des_access_acl_name     = try(user.v3_authentication.privacy.des.enable ? user.v3_authentication.privacy.des.access.acl_name : null, null)

    # 3DES privacy settings
    v3_auth_priv_des3_password = try(user.v3_authentication.privacy.des3.enable ? user.v3_authentication.privacy.des3.password : null, null)

    # 3DES access settings
    v3_auth_priv_des3_access_ipv6_acl     = try(user.v3_authentication.privacy.des3.enable ? user.v3_authentication.privacy.des3.access.ipv6_acl : null, null)
    v3_auth_priv_des3_access_standard_acl = try(user.v3_authentication.privacy.des3.enable ? user.v3_authentication.privacy.des3.access.standard_acl : null, null)
    v3_auth_priv_des3_access_acl_name     = try(user.v3_authentication.privacy.des3.enable ? user.v3_authentication.privacy.des3.access.acl_name : null, null)
  }]

  lifecycle {
    ignore_changes = [
      hosts, # Workaround as current resource has "community_or_user" as 'write-only' *and* 'id' attribute
      vrf_hosts,
    ]
  }

  depends_on = [
    iosxe_cli.cli_pre_9,
    iosxe_interface_ethernet.ethernet,
    iosxe_interface_ethernet.ethernet_sub,
    iosxe_interface_loopback.loopback,
    iosxe_interface_vlan.vlan,
    iosxe_interface_port_channel.port_channel,
    iosxe_interface_port_channel_subinterface.port_channel_subinterface,
    iosxe_access_list_standard.access_list_standard,
    iosxe_access_list_extended.access_list_extended,
    iosxe_access_list_ipv6.access_list_ipv6,
    iosxe_vrf.vrf
  ]
}
