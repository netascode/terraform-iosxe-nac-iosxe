from nac_validate import RuleBase, Violation


class Rule(RuleBase):
    id = "204"
    description = "Verify prefix-list ge/le values form a valid range"
    severity = "HIGH"

    title = "INVALID PREFIX-LIST GE/LE RANGE"
    affected_items_label = "Prefix-list entries with an invalid ge/le range"
    explanation = """\
IOS-XE requires the 'ge' and 'le' values of a prefix-list entry to satisfy
prefix-length < ge <= le <= 32 (128 for IPv6). An entry where ge is larger
than le, or where ge or le is not longer than the prefix length, is
rejected by the device."""
    recommendation = """\
Choose ge/le values longer than the prefix length with ge <= le:

  iosxe:
    devices:
      - name: Router1
        configuration:
          prefix_lists:
            - name: PL1
              seqs:
                - seq: 10
                  action: permit
                  prefix: 10.0.0.0/8
                  greater_equal: 16
                  less_equal: 24"""

    @staticmethod
    def _get_prefix_length(prefix):
        if not prefix or not isinstance(prefix, str) or "/" not in prefix:
            return None
        try:
            return int(prefix.split("/")[1])
        except (ValueError, IndexError):
            return None

    @staticmethod
    def _get_max_prefix_length(prefix):
        if prefix and isinstance(prefix, str) and ":" in prefix.split("/")[0]:
            return 128
        return 32

    @classmethod
    def match(cls, inventory):
        violations = []
        for device in (inventory.get("iosxe") or {}).get("devices") or []:
            device_name = device.get("name", "")
            config = device.get("configuration") or {}
            for prefix_list in config.get("prefix_lists") or []:
                pl_name = prefix_list.get("name", "")
                for seq_entry in prefix_list.get("seqs") or []:
                    ge = seq_entry.get("greater_equal")
                    le = seq_entry.get("less_equal")
                    if ge is None and le is None:
                        continue
                    seq = seq_entry.get("seq")
                    prefix = seq_entry.get("prefix")
                    prefix_len = cls._get_prefix_length(prefix)
                    max_len = cls._get_max_prefix_length(prefix)
                    path = (
                        f"iosxe.devices[name={device_name}].configuration"
                        f".prefix_lists[name={pl_name}].seqs[seq={seq}]"
                    )
                    details = {
                        "device": device_name,
                        "prefix_list": pl_name,
                        "seq": seq,
                        "prefix": prefix,
                        "greater_equal": ge,
                        "less_equal": le,
                        "max_prefix_length": max_len,
                    }
                    messages = []
                    if ge is not None and le is not None and ge > le:
                        messages.append(
                            f"greater_equal ({ge}) is greater than less_equal ({le})"
                        )
                    if prefix_len is not None:
                        if ge is not None and ge <= prefix_len:
                            messages.append(
                                f"greater_equal ({ge}) must be greater than "
                                f"the prefix length (/{prefix_len})"
                            )
                        if le is not None and le <= prefix_len:
                            messages.append(
                                f"less_equal ({le}) must be greater than "
                                f"the prefix length (/{prefix_len})"
                            )
                    violations.extend(
                        Violation(message=message, path=path, details=details)
                        for message in messages
                    )
        return violations
