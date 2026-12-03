#!/usr/bin/env python3
"""Deterministic tabletop model; not an IKE/IPsec implementation."""

from dataclasses import dataclass
import ipaddress


@dataclass(frozen=True)
class Lab:
    vpc: ipaddress.IPv4Network
    remote: ipaddress.IPv4Network
    ike_proposal: str = "ikev2:aes256-sha256:dh14"
    psk_matches: bool = True
    tunnel_up: bool = True
    route_propagated: bool = True
    security_group_allows: bool = True


def evaluate(lab: Lab, source: str, destination: str) -> str:
    src, dst = ipaddress.ip_address(source), ipaddress.ip_address(destination)
    if lab.vpc.overlaps(lab.remote):
        return "BLOCKED: overlapping network ranges; routing is ambiguous"
    if lab.ike_proposal != "ikev2:aes256-sha256:dh14":
        return "BLOCKED: no matching IKE/IPsec proposal"
    if not lab.psk_matches:
        return "BLOCKED: peer authentication failed"
    if not lab.tunnel_up:
        return "BLOCKED: tunnel is down"
    if not lab.route_propagated:
        return "BLOCKED: remote route is missing"
    if not lab.security_group_allows:
        return "BLOCKED: destination security group denied the flow"
    if (src in lab.vpc and dst in lab.remote) or (src in lab.remote and dst in lab.vpc):
        return "ALLOWED: routed through the simulated IPsec tunnel (logical model)"
    return "BLOCKED: source and destination are outside the configured networks"


def main() -> None:
    vpc, remote = ipaddress.ip_network("10.20.0.0/16"), ipaddress.ip_network("192.168.50.0/24")
    cases = [
        ("healthy bidirectional path", Lab(vpc, remote), "10.20.1.10", "192.168.50.25", True),
        ("bad pre-shared key", Lab(vpc, remote, psk_matches=False), "10.20.1.10", "192.168.50.25", False),
        ("proposal mismatch", Lab(vpc, remote, ike_proposal="ikev2:aes128-sha1:dh2"), "10.20.1.10", "192.168.50.25", False),
        ("tunnel down", Lab(vpc, remote, tunnel_up=False), "10.20.1.10", "192.168.50.25", False),
        ("route missing", Lab(vpc, remote, route_propagated=False), "10.20.1.10", "192.168.50.25", False),
        ("security group denied", Lab(vpc, remote, security_group_allows=False), "10.20.1.10", "192.168.50.25", False),
        ("overlapping CIDRs", Lab(vpc, ipaddress.ip_network("10.20.8.0/21")), "10.20.1.10", "10.20.8.10", False),
        ("outside configured ranges", Lab(vpc, remote), "10.20.1.10", "203.0.113.10", False),
    ]
    failures = 0
    for name, lab, src, dst, expected_allowed in cases:
        result = evaluate(lab, src, dst)
        passed = result.startswith("ALLOWED") == expected_allowed
        failures += not passed
        print(f"{'PASS' if passed else 'FAIL'} | {name} | {result}")
    print(f"\n{len(cases) - failures}/{len(cases)} scenarios matched expected behavior.")
    print("Simulation only: no IKE/IPsec packets, encryption, AWS resources, or live tunnel were created.")
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
