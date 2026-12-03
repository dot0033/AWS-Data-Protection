# VPN and IPsec Architecture

## 1. Objective

This document describes a reference site-to-site VPN architecture and the security properties provided by IPsec.

## 2. Reference Architecture

    On-Premises Network
          |
          v
    Customer Gateway Device
          |
          | IPsec VPN tunnel over an untrusted network
          |
          v
    AWS VPN Endpoint
          |
          v
    Amazon VPC and Private Resources

This diagram is a conceptual architecture. It is not evidence that a VPN tunnel or VPN gateway was created in the AWS account.

## 3. IPsec Security Properties

IPsec can provide network-layer protection between configured peers, including:

- Confidentiality through encryption.
- Integrity protection against unauthorized modification.
- Peer authentication, depending on the selected configuration.
- Replay protection through supported protocol mechanisms.

The exact protections depend on the negotiated algorithms, authentication method, and tunnel configuration.

## 4. Site-to-Site VPN Design Considerations

A production design should consider:

1. Non-overlapping on-premises and VPC CIDR ranges.
2. Appropriate customer gateway and AWS-side configuration.
3. Strong supported cryptographic proposals.
4. Secure storage and rotation of authentication material.
5. Routing configuration and access restrictions.
6. Tunnel health monitoring and alerting.
7. Redundancy and failover requirements.
8. Operational ownership and incident response.

AWS Site-to-Site VPN commonly uses IPsec tunnels to connect a customer network with an AWS network endpoint.

## 5. Security Boundaries

A VPN tunnel protects traffic between configured tunnel endpoints. It does not automatically make every resource behind those endpoints trusted.

Additional controls should include least-privilege security group rules, network ACLs where appropriate, host-level controls, identity-based access, and application-layer encryption where required.

## 6. Cost and Implementation Scope

This project documents the architecture and security considerations only. No AWS VPN gateway, customer gateway resource, or VPN tunnel is claimed as deployed.

Before implementing a real VPN, review the current AWS pricing, account credits, network requirements, and cleanup procedure.

## 7. Repeatable AWS Lab

The optional CloudFormation template `templates/site-to-site-vpn.json` creates a virtual private gateway, attaches it to one existing VPC, creates a customer gateway and a static-routing VPN connection, and propagates the remote CIDR into the selected VPC route tables. Run `scripts/05-deploy-site-to-site-vpn.sh` only after supplying:

- An existing VPC that has no attached virtual private gateway.
- The remote device's globally routable public IPv4 address.
- A non-overlapping remote network CIDR.
- Route table IDs belonging to that VPC.
- The remote device's configuration matching the two AWS tunnels.

The script saves the generated customer-gateway configuration, including tunnel authentication material, outside the repository with file mode `600`. Treat it as a secret. The remote gateway must be configured separately; a newly created AWS connection does not mean the tunnels are UP. Use `scripts/06-delete-site-to-site-vpn.sh` to delete the CloudFormation stack and release its VPN resources after the lab.

The VPN has an hourly connection charge while provisioned, plus data-transfer and public IPv4 charges. AWS lists current rates and regional examples on the [Site-to-Site VPN pricing page](https://aws.amazon.com/vpn/pricing/). A budget alert sends a notification; it is not a spending cap.

## 8. No-cost Scenario Simulation

Run `python3 week-3-transit-secrets/scripts/07-simulate-vpn-ipsec.py` from the repository root. The deterministic tabletop model uses a sample VPC (`10.20.0.0/16`) and remote network (`192.168.50.0/24`) and exercises a healthy path, bad PSK, proposal mismatch, tunnel-down state, missing route, security-group denial, overlapping CIDRs, and out-of-scope traffic. It should report 8/8 expected outcomes.

This is a routing and control-flow simulation. It does not implement cryptography or IKE/IPsec, exchange packets, provision AWS resources, or demonstrate a live encrypted tunnel. A packet-level lab needs two Linux gateways with strongSwan in an isolated environment that supports privileged networking; traffic can then be inspected on the outside and inside interfaces.
