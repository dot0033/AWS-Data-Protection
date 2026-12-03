#!/usr/bin/env bash
# Deploy the parameterized CloudFormation VPN stack and save tunnel config securely.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli

: "${VPC_ID:?Set VPC_ID to the target VPC}"
: "${CUSTOMER_GATEWAY_IP:?Set CUSTOMER_GATEWAY_IP to the remote device's public IPv4}"
: "${REMOTE_NETWORK_CIDR:?Set REMOTE_NETWORK_CIDR to a non-overlapping remote CIDR}"
: "${ROUTE_TABLE_IDS:?Set ROUTE_TABLE_IDS to comma-separated target route table IDs}"
STACK_NAME="${STACK_NAME:-dp-week3-site-to-site-vpn}"
[[ "$STACK_NAME" == dp-week3-* ]] || { echo 'STACK_NAME must start with dp-week3-.' >&2; exit 1; }

vpc_cidr="$(aws ec2 describe-vpcs --vpc-ids "$VPC_ID" --region "$AWS_REGION" \
  --query 'Vpcs[0].CidrBlock' --output text)"
existing_vgw="$(aws ec2 describe-vpn-gateways --region "$AWS_REGION" \
  --filters "Name=attachment.vpc-id,Values=$VPC_ID" \
  --query 'VpnGateways[].VpnGatewayId' --output text)"
[[ -z "$existing_vgw" || "$existing_vgw" == 'None' ]] || {
  echo "VPC $VPC_ID already has a VPN gateway attachment ($existing_vgw). Refusing to create a second one." >&2
  exit 1
}
IFS=',' read -r -a route_table_ids <<< "$ROUTE_TABLE_IDS"
route_table_vpcs="$(aws ec2 describe-route-tables --route-table-ids "${route_table_ids[@]}" \
  --region "$AWS_REGION" --query 'RouteTables[].VpcId' --output text)"
python3 - "$CUSTOMER_GATEWAY_IP" "$REMOTE_NETWORK_CIDR" "$vpc_cidr" "$VPC_ID" "$route_table_vpcs" <<'PY'
import ipaddress
import sys

public_ip, remote_cidr, vpc_cidr, vpc_id, *route_vpcs = sys.argv[1:]
ip = ipaddress.IPv4Address(public_ip)
remote = ipaddress.IPv4Network(remote_cidr, strict=False)
vpc = ipaddress.IPv4Network(vpc_cidr, strict=False)
route_vpcs = route_vpcs[0].split() if route_vpcs else []
if not ip.is_global:
    raise SystemExit("Customer gateway IP must be a globally routable IPv4 address.")
if remote.overlaps(vpc):
    raise SystemExit(f"Remote CIDR {remote} overlaps VPC CIDR {vpc}.")
if not route_vpcs or any(route_vpc != vpc_id for route_vpc in route_vpcs):
    raise SystemExit(f"Every supplied route table must belong to VPC {vpc_id}.")
PY

STATE_DIR="${WEEK3_AWS_STATE_DIR:-${TMPDIR:-/tmp}/week3-aws}"
mkdir -p "$STATE_DIR"
chmod 700 "$STATE_DIR"
umask 077

cat <<REVIEW
This will create an AWS Site-to-Site VPN in $AWS_REGION:
  VPC: $VPC_ID
  Remote VPN endpoint: $CUSTOMER_GATEWAY_IP
  Remote network: $REMOTE_NETWORK_CIDR
  Route tables: $ROUTE_TABLE_IDS
AWS charges apply while the VPN connection remains provisioned. Verify the remote endpoint is configured before expecting tunnel status UP.
REVIEW
read -r -p 'Type CREATE-WEEK3-VPN to continue: ' confirmation
[[ "$confirmation" == 'CREATE-WEEK3-VPN' ]] || { echo 'Cancelled.'; exit 1; }

aws cloudformation deploy \
  --template-file "$SCRIPT_DIR/../templates/site-to-site-vpn.json" \
  --stack-name "$STACK_NAME" \
  --parameter-overrides \
    "VpcId=$VPC_ID" \
    "CustomerGatewayIp=$CUSTOMER_GATEWAY_IP" \
    "RemoteNetworkCidr=$REMOTE_NETWORK_CIDR" \
    "RouteTableIds=$ROUTE_TABLE_IDS" \
  --tags Project=aws-data-protection Week=3 \
  --region "$AWS_REGION"

aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$AWS_REGION" \
  --query 'Stacks[0].Outputs' --output table
vpn_id="$(aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$AWS_REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='VpnConnectionId'].OutputValue | [0]" --output text)"
aws ec2 describe-vpn-connections --vpn-connection-ids "$vpn_id" --region "$AWS_REGION" \
  --query 'VpnConnections[0].CustomerGatewayConfiguration' --output text \
  > "$STATE_DIR/site-to-site-vpn-configuration.xml"
chmod 600 "$STATE_DIR/site-to-site-vpn-configuration.xml"
printf 'Sensitive customer-gateway configuration saved to %s (mode 600). Do not commit or share it publicly.\n' \
  "$STATE_DIR/site-to-site-vpn-configuration.xml"
