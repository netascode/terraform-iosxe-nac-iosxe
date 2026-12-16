<!-- BEGIN_TF_DOCS -->
# Terraform Network-as-Code Cisco IOS-XE Module

A Terraform module to configure Cisco IOS-XE devices.

## Usage

This module supports an inventory driven approach, where a complete IOS-XE configuration or parts of it are either modeled in one or more YAML files or natively using Terraform variables.

## Examples

Configuring an IOS-XE system configuration using YAML:

#### `system.nac.yaml`

```yaml
iosxe:
  devices:
    - name: Switch1
      host: 1.2.3.4
      configuration:
        system:
          hostname: Switch1
          mtu: 9198
```

#### `main.tf`

```hcl
module "iosxe" {
  source  = "netascode/nac-iosxe/iosxe"
  version = ">= 0.1.0"

  yaml_files = ["system.nac.yaml"]
}
```

## Notes

### Web authentication and IBNS 2.0

Configuring `policy.parameter_map_webauth_global` (or any other web authentication parameter map) converts the device to IBNS 2.0 (new-style) session management. IOS-XE rewrites `authentication mac-move` as `access-session mac-move`, removes the `ip admission` defaults and creates default `service-template`s. The conversion happens over NETCONF as well as the CLI, cannot be reversed from the CLI, and is not undone by `terraform destroy`. After the first apply, values read from the device may drift against the `system` attributes `authentication_mac_move_*` and `access_session_mac_move_deny`, and against `service_templates`. The module does not try to prevent this.

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_iosxe"></a> [iosxe](#requirement\_iosxe) | >= 1.3.0 |
| <a name="requirement_local"></a> [local](#requirement\_local) | >= 2.5.0, < 3.0.0 |
| <a name="requirement_utils"></a> [utils](#requirement\_utils) | >= 2.1.0, < 3.0.0 |
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_device_transaction"></a> [device\_transaction](#input\_device\_transaction) | Enable device transaction mode. This will group all changes into a single transaction. | `bool` | `false` | no |
| <a name="input_managed_device_groups"></a> [managed\_device\_groups](#input\_managed\_device\_groups) | List of device group names to be managed. By default all device groups will be managed. | `list(string)` | `[]` | no |
| <a name="input_managed_devices"></a> [managed\_devices](#input\_managed\_devices) | List of device names to be managed. By default all devices will be managed. | `list(string)` | `[]` | no |
| <a name="input_model"></a> [model](#input\_model) | As an alternative to YAML files, a native Terraform data structure can be provided as well. | `map(any)` | `{}` | no |
| <a name="input_save_config"></a> [save\_config](#input\_save\_config) | Write changes to startup-config on all devices. | `bool` | `false` | no |
| <a name="input_template_directories"></a> [template\_directories](#input\_template\_directories) | List of paths to directories containing template files. | `list(string)` | `[]` | no |
| <a name="input_template_files"></a> [template\_files](#input\_template\_files) | List of paths to template files. | `list(string)` | `[]` | no |
| <a name="input_write_model_file"></a> [write\_model\_file](#input\_write\_model\_file) | Write the rendered data model to a single YAML file, e.g. for validation, testing and troubleshooting. Value is a path relative to the root module. Set to an empty string to disable. | `string` | `"model.yaml"` | no |
| <a name="input_yaml_directories"></a> [yaml\_directories](#input\_yaml\_directories) | List of paths to YAML directories. | `list(string)` | `[]` | no |
| <a name="input_yaml_files"></a> [yaml\_files](#input\_yaml\_files) | List of paths to YAML files. | `list(string)` | `[]` | no |
## Outputs

No outputs.
## Resources

| Name | Type |
|------|------|
| [iosxe_aaa.aaa](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/aaa) | resource |
| [iosxe_aaa_accounting.aaa_accounting](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/aaa_accounting) | resource |
| [iosxe_aaa_authentication.aaa_authentication](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/aaa_authentication) | resource |
| [iosxe_aaa_authorization.aaa_authorization](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/aaa_authorization) | resource |
| [iosxe_access_list_extended.access_list_extended](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/access_list_extended) | resource |
| [iosxe_access_list_ipv6.access_list_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/access_list_ipv6) | resource |
| [iosxe_access_list_role_based.access_list_role_based](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/access_list_role_based) | resource |
| [iosxe_access_list_standard.access_list_standard](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/access_list_standard) | resource |
| [iosxe_arp.arp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/arp) | resource |
| [iosxe_as_path_access_list.as_path_access_list](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/as_path_access_list) | resource |
| [iosxe_banner.banner](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/banner) | resource |
| [iosxe_bfd.bfd](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bfd) | resource |
| [iosxe_bfd_template_multi_hop.bfd_template_multi_hop](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bfd_template_multi_hop) | resource |
| [iosxe_bfd_template_single_hop.bfd_template_single_hop](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bfd_template_single_hop) | resource |
| [iosxe_bgp.bgp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp) | resource |
| [iosxe_bgp_address_family_ipv4.bgp_address_family_ipv4](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_ipv4) | resource |
| [iosxe_bgp_address_family_ipv4_mvpn.bgp_address_family_ipv4_mvpn](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_ipv4_mvpn) | resource |
| [iosxe_bgp_address_family_ipv4_vrf.bgp_address_family_ipv4_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_ipv4_vrf) | resource |
| [iosxe_bgp_address_family_ipv6.bgp_address_family_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_ipv6) | resource |
| [iosxe_bgp_address_family_ipv6_vrf.bgp_address_family_ipv6_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_ipv6_vrf) | resource |
| [iosxe_bgp_address_family_l2vpn.bgp_address_family_l2vpn](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_l2vpn) | resource |
| [iosxe_bgp_address_family_vpnv4.bgp_address_family_vpnv4](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_vpnv4) | resource |
| [iosxe_bgp_address_family_vpnv6.bgp_address_family_vpnv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_address_family_vpnv6) | resource |
| [iosxe_bgp_bmp_server.bgp_bmp_server](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_bmp_server) | resource |
| [iosxe_bgp_ipv4_mvpn_neighbor.bgp_ipv4_mvpn_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_ipv4_mvpn_neighbor) | resource |
| [iosxe_bgp_ipv4_unicast_neighbor.bgp_ipv4_unicast_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_ipv4_unicast_neighbor) | resource |
| [iosxe_bgp_ipv4_unicast_vrf_neighbor.bgp_ipv4_unicast_vrf_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_ipv4_unicast_vrf_neighbor) | resource |
| [iosxe_bgp_ipv6_unicast_neighbor.bgp_ipv6_unicast_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_ipv6_unicast_neighbor) | resource |
| [iosxe_bgp_l2vpn_evpn_neighbor.bgp_l2vpn_evpn_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_l2vpn_evpn_neighbor) | resource |
| [iosxe_bgp_neighbor.bgp_neighbor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_neighbor) | resource |
| [iosxe_bgp_peer_policy_template.bgp_peer_policy_template](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_peer_policy_template) | resource |
| [iosxe_bgp_peer_session_template.bgp_peer_session_template](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bgp_peer_session_template) | resource |
| [iosxe_bridge_domain.bridge_domain](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/bridge_domain) | resource |
| [iosxe_cdp.cdp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cdp) | resource |
| [iosxe_class_map.class_map](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/class_map) | resource |
| [iosxe_class_map.class_map_nested](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/class_map) | resource |
| [iosxe_cli.cli_0](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_1](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_2](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_4](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_5](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_7](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_8](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_9](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_0](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_1](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_2](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_4](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_5](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_7](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_8](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_cli.cli_pre_9](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cli) | resource |
| [iosxe_clock.clock](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/clock) | resource |
| [iosxe_commit.commit](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/commit) | resource |
| [iosxe_community_list_expanded.community_list_expanded](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/community_list_expanded) | resource |
| [iosxe_community_list_standard.community_list_standard](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/community_list_standard) | resource |
| [iosxe_crypto.crypto_engine](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto) | resource |
| [iosxe_crypto_gdoi.crypto_gdoi](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_gdoi) | resource |
| [iosxe_crypto_ikev2.crypto_ikev2](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ikev2) | resource |
| [iosxe_crypto_ikev2_keyring.crypto_ikev2_keyring](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ikev2_keyring) | resource |
| [iosxe_crypto_ikev2_policy.crypto_ikev2_policy](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ikev2_policy) | resource |
| [iosxe_crypto_ikev2_profile.crypto_ikev2_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ikev2_profile) | resource |
| [iosxe_crypto_ikev2_proposal.crypto_ikev2_proposal](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ikev2_proposal) | resource |
| [iosxe_crypto_ipsec_profile.crypto_ipsec_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ipsec_profile) | resource |
| [iosxe_crypto_ipsec_transform_set.crypto_ipsec_transform_set](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_ipsec_transform_set) | resource |
| [iosxe_crypto_map_gdoi.crypto_map_gdoi](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_map_gdoi) | resource |
| [iosxe_crypto_pki.crypto_pki](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/crypto_pki) | resource |
| [iosxe_cts.cts](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/cts) | resource |
| [iosxe_device_sensor.device_sensor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/device_sensor) | resource |
| [iosxe_device_tracking.device_tracking](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/device_tracking) | resource |
| [iosxe_dhcp.dhcp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/dhcp) | resource |
| [iosxe_dot1x.dot1x](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/dot1x) | resource |
| [iosxe_eap_profile.eap_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/eap_profile) | resource |
| [iosxe_eem.eem](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/eem) | resource |
| [iosxe_eigrp.eigrp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/eigrp) | resource |
| [iosxe_eigrp_vrf.eigrp_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/eigrp_vrf) | resource |
| [iosxe_errdisable.errdisable](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/errdisable) | resource |
| [iosxe_evpn.evpn](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/evpn) | resource |
| [iosxe_evpn_ethernet_segment.evpn_ethernet_segment](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/evpn_ethernet_segment) | resource |
| [iosxe_evpn_instance.evpn_instance](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/evpn_instance) | resource |
| [iosxe_fhrp.fhrp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/fhrp) | resource |
| [iosxe_flow_exporter.flow_exporter](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/flow_exporter) | resource |
| [iosxe_flow_monitor.flow_monitor](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/flow_monitor) | resource |
| [iosxe_flow_record.flow_record](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/flow_record) | resource |
| [iosxe_interface_bdi.bdi](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_bdi) | resource |
| [iosxe_interface_ethernet.ethernet](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ethernet) | resource |
| [iosxe_interface_ethernet.ethernet_sub](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ethernet) | resource |
| [iosxe_interface_ethernet.ethernet_subinterface](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ethernet) | resource |
| [iosxe_interface_ethernet.ethernet_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ethernet) | resource |
| [iosxe_interface_hsrp.hsrp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_hsrp) | resource |
| [iosxe_interface_hsrp.hsrp_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_hsrp) | resource |
| [iosxe_interface_isis.ethernet_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_isis.ethernet_subinterface_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_isis.loopback_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_isis.port_channel_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_isis.port_channel_subinterface_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_isis.vlan_isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_isis) | resource |
| [iosxe_interface_loopback.loopback](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_loopback) | resource |
| [iosxe_interface_mpls.ethernet_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.ethernet_mpls_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.ethernet_subinterface_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.loopback_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.port_channel_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.port_channel_subinterface_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_mpls.vlan_mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_mpls) | resource |
| [iosxe_interface_nve.nve](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_nve) | resource |
| [iosxe_interface_ospf.ethernet_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.ethernet_ospf_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.ethernet_subinterface_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.loopback_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.port_channel_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.port_channel_subinterface_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.tunnel_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospf.vlan_ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospf) | resource |
| [iosxe_interface_ospfv3.ethernet_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.ethernet_ospfv3_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.ethernet_subinterface_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.loopback_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.port_channel_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.port_channel_subinterface_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.tunnel_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_ospfv3.vlan_ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_ospfv3) | resource |
| [iosxe_interface_pim.ethernet_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.ethernet_pim_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.ethernet_subinterface_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.loopback_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.port_channel_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.port_channel_subinterface_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.tunnel_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim.vlan_pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim) | resource |
| [iosxe_interface_pim_ipv6.ethernet_pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_pim_ipv6.ethernet_pim_ipv6_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_pim_ipv6.loopback_pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_pim_ipv6.port_channel_pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_pim_ipv6.tunnel_pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_pim_ipv6.vlan_pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_pim_ipv6) | resource |
| [iosxe_interface_port_channel.port_channel](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_port_channel) | resource |
| [iosxe_interface_port_channel_subinterface.port_channel_subinterface](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_port_channel_subinterface) | resource |
| [iosxe_interface_stackwise_virtual.stackwise_virtual_interface](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_stackwise_virtual) | resource |
| [iosxe_interface_switchport.ethernet_switchport](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_switchport) | resource |
| [iosxe_interface_switchport.ethernet_switchport_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_switchport) | resource |
| [iosxe_interface_switchport.port_channel_switchport](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_switchport) | resource |
| [iosxe_interface_tunnel.tunnel](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_tunnel) | resource |
| [iosxe_interface_vlan.vlan](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_vlan) | resource |
| [iosxe_interface_vrrp.vrrp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_vrrp) | resource |
| [iosxe_interface_vrrp.vrrp_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_vrrp) | resource |
| [iosxe_interface_vrrp_v2.vrrp_v2](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_vrrp_v2) | resource |
| [iosxe_interface_vrrp_v2.vrrp_v2_unmanaged](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/interface_vrrp_v2) | resource |
| [iosxe_ipv6_local_pool.ipv6_local_pool](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ipv6_local_pool) | resource |
| [iosxe_ipv6_prefix_list.ipv6_prefix_list](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ipv6_prefix_list) | resource |
| [iosxe_isis.isis](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/isis) | resource |
| [iosxe_key_chain.key_chain](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/key_chain) | resource |
| [iosxe_l2_vfi.l2_vfi](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/l2_vfi) | resource |
| [iosxe_large_community_list_expanded.large_community_list_expanded](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/large_community_list_expanded) | resource |
| [iosxe_license.license](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/license) | resource |
| [iosxe_line.line](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/line) | resource |
| [iosxe_lldp.lldp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/lldp) | resource |
| [iosxe_logging.logging](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/logging) | resource |
| [iosxe_mdt_subscription.mdt_subscription](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/mdt_subscription) | resource |
| [iosxe_monitor_session.monitor_session](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/monitor_session) | resource |
| [iosxe_mpls.mpls](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/mpls) | resource |
| [iosxe_msdp.msdp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/msdp) | resource |
| [iosxe_multicast.multicast](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/multicast) | resource |
| [iosxe_nat.nat](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/nat) | resource |
| [iosxe_ntp.ntp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ntp) | resource |
| [iosxe_object_group.object_group](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/object_group) | resource |
| [iosxe_ospf.ospf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ospf) | resource |
| [iosxe_ospf_vrf.ospf_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ospf_vrf) | resource |
| [iosxe_ospfv3.ospfv3](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ospfv3) | resource |
| [iosxe_ospfv3_address_family_ipv4_vrf.ospfv3_af_ipv4_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ospfv3_address_family_ipv4_vrf) | resource |
| [iosxe_ospfv3_address_family_ipv6_vrf.ospfv3_af_ipv6_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/ospfv3_address_family_ipv6_vrf) | resource |
| [iosxe_parameter_map.parameter_map](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/parameter_map) | resource |
| [iosxe_parameter_map_webauth_global.parameter_map_webauth_global](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/parameter_map_webauth_global) | resource |
| [iosxe_pim.pim](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/pim) | resource |
| [iosxe_pim_ipv6.pim_ipv6](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/pim_ipv6) | resource |
| [iosxe_platform.platform](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/platform) | resource |
| [iosxe_policy_map.policy_map](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/policy_map) | resource |
| [iosxe_policy_map.policy_map_nested](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/policy_map) | resource |
| [iosxe_policy_map_event.policy_map_event](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/policy_map_event) | resource |
| [iosxe_prefix_list.prefix_list](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/prefix_list) | resource |
| [iosxe_privilege.privilege](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/privilege) | resource |
| [iosxe_qos.qos](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/qos) | resource |
| [iosxe_radius.radius](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/radius) | resource |
| [iosxe_radius_server.radius_server](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/radius_server) | resource |
| [iosxe_route_map.route_map](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/route_map) | resource |
| [iosxe_service.service](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/service) | resource |
| [iosxe_service_template.service_template](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/service_template) | resource |
| [iosxe_sla.sla](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/sla) | resource |
| [iosxe_snmp_server.snmp_server](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/snmp_server) | resource |
| [iosxe_spanning_tree.spanning_tree](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/spanning_tree) | resource |
| [iosxe_stackwise_virtual.stackwise_virtual](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/stackwise_virtual) | resource |
| [iosxe_static_route.static_route](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/static_route) | resource |
| [iosxe_static_routes_vrf.static_routes_vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/static_routes_vrf) | resource |
| [iosxe_switch.switch](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/switch) | resource |
| [iosxe_system.system](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/system) | resource |
| [iosxe_tacacs.tacacs](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/tacacs) | resource |
| [iosxe_tacacs_server.tacacs_server](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/tacacs_server) | resource |
| [iosxe_template.template](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/template) | resource |
| [iosxe_udld.udld](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/udld) | resource |
| [iosxe_username.username](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/username) | resource |
| [iosxe_vlan.vlan](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan) | resource |
| [iosxe_vlan.vlan_private_association](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan) | resource |
| [iosxe_vlan_access_map.vlan_access_map](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan_access_map) | resource |
| [iosxe_vlan_configuration.vlan_configuration](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan_configuration) | resource |
| [iosxe_vlan_filter.vlan_filter](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan_filter) | resource |
| [iosxe_vlan_group.vlan_group](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vlan_group) | resource |
| [iosxe_vrf.vrf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vrf) | resource |
| [iosxe_vtp.vtp](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/vtp) | resource |
| [iosxe_wireless_ap_filter.wireless_ap_filter](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_filter) | resource |
| [iosxe_wireless_ap_filter_priority.wireless_ap_filter_priority](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_filter_priority) | resource |
| [iosxe_wireless_ap_join_profile.wireless_ap_join_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_join_profile) | resource |
| [iosxe_wireless_ap_location.wireless_ap_location](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_location) | resource |
| [iosxe_wireless_ap_packet_capture_profile.wireless_ap_packet_capture_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_packet_capture_profile) | resource |
| [iosxe_wireless_ap_tag_source_priority.wireless_ap_tag_source_priority](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_tag_source_priority) | resource |
| [iosxe_wireless_ap_tags.wireless_ap_tags](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_ap_tags) | resource |
| [iosxe_wireless_apf.wireless_apf](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_apf) | resource |
| [iosxe_wireless_country.wireless_country](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_country) | resource |
| [iosxe_wireless_dot11_band.wireless_dot11_band](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_dot11_band) | resource |
| [iosxe_wireless_flex_profile.wireless_flex_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_flex_profile) | resource |
| [iosxe_wireless_general.wireless_general](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_general) | resource |
| [iosxe_wireless_location.wireless_location](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_location) | resource |
| [iosxe_wireless_media_stream.wireless_media_stream](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_media_stream) | resource |
| [iosxe_wireless_media_stream_group.wireless_media_stream_group](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_media_stream_group) | resource |
| [iosxe_wireless_mesh_profile.wireless_mesh_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_mesh_profile) | resource |
| [iosxe_wireless_mobility.wireless_mobility](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_mobility) | resource |
| [iosxe_wireless_multi_bssid_profile.wireless_multi_bssid_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_multi_bssid_profile) | resource |
| [iosxe_wireless_policy_profile.wireless_policy_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_policy_profile) | resource |
| [iosxe_wireless_policy_tag.wireless_policy_tag](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_policy_tag) | resource |
| [iosxe_wireless_rf_profile.wireless_rf_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rf_profile) | resource |
| [iosxe_wireless_rf_profile_default.wireless_rf_profile_default](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rf_profile_default) | resource |
| [iosxe_wireless_rf_tag.wireless_rf_tag](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rf_tag) | resource |
| [iosxe_wireless_rfid.wireless_rfid](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rfid) | resource |
| [iosxe_wireless_rogue.wireless_rogue](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rogue) | resource |
| [iosxe_wireless_rrm.wireless_rrm](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rrm) | resource |
| [iosxe_wireless_rrm_group.wireless_rrm_group](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_rrm_group) | resource |
| [iosxe_wireless_site_tag.wireless_site_tag](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_site_tag) | resource |
| [iosxe_wireless_system.wireless_system](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_system) | resource |
| [iosxe_wireless_wlan_profile.wireless_wlan_profile](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/wireless_wlan_profile) | resource |
| [iosxe_zone_pair_security.zone_pair_security](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/zone_pair_security) | resource |
| [iosxe_zone_security.zone_security](https://registry.terraform.io/providers/CiscoDevNet/iosxe/latest/docs/resources/zone_security) | resource |
| [local_sensitive_file.model](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/sensitive_file) | resource |
## Modules

No modules.
<!-- END_TF_DOCS -->