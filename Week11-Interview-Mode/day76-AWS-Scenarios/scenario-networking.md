# Scenario 1 — Private EC2 to Third-Party Database

## 1. Problem Statement

An application runs on EC2 instances in private subnets across
multiple Availability Zones. It must connect to an external
third-party database that accepts connections only from
allowlisted static public IP addresses.

The application instances must remain private and must not
receive public IP addresses.

## 2. Proposed Architecture

I would deploy the application EC2 instances in private subnets
across at least two Availability Zones.

Each Availability Zone would have:

- A public subnet.
- A NAT Gateway deployed in the public subnet.
- An Elastic IP associated with the NAT Gateway.
- A private application subnet.
- A route from the private subnet to its same-AZ NAT Gateway.

The public subnet route table would have a route to the Internet
Gateway.

The private subnet route table would send outbound internet
traffic through the NAT Gateway.

## 3. Traffic Flow

1. The EC2 application initiates a database connection.
2. The private subnet route table forwards the traffic to its
   NAT Gateway.
3. The NAT Gateway translates the private source IP.
4. The NAT Gateway uses its associated Elastic IP for outbound
   internet communication.
5. The third-party database sees the NAT Gateway Elastic IP.
6. The provider accepts the connection because the source IP
   is allowlisted.
7. Return traffic travels through the NAT Gateway to EC2.

## 4. Security Controls

- EC2 instances remain in private subnets.
- No public IP addresses are assigned to application instances.
- Security Group egress is restricted to the database's
  destination IP/CIDR and required port where practical.
- TLS is required for database communication.
- Database credentials are stored in AWS Secrets Manager.
- EC2 accesses the secret through an IAM Instance Profile.
- The IAM role is granted only the required secret-reading
  permissions.
- Credentials are never hardcoded in application source code.

## 5. High Availability

I would deploy one NAT Gateway in each Availability Zone.

Each private subnet would route outbound traffic through the
NAT Gateway in its own Availability Zone.

This reduces cross-AZ dependencies and improves resilience
if a single Availability Zone experiences an issue.

The third-party provider must allowlist both NAT Gateway
Elastic IP addresses.

## 6. Alternatives

If supported by the third-party provider, I would evaluate:

- AWS PrivateLink for private service connectivity.
- Site-to-Site VPN for encrypted private network connectivity.
- AWS Direct Connect for dedicated network connectivity.

These alternatives may avoid routing the database traffic
through the public internet.

## 7. Trade-Offs

A single NAT Gateway is less expensive but creates an
Availability Zone dependency for outbound connectivity.

One NAT Gateway per AZ improves availability but increases
hourly and data-processing costs.

A multi-AZ NAT design also requires the third-party provider
to allowlist multiple Elastic IP addresses.

Private connectivity alternatives may improve network
isolation but require provider support and additional setup.

## 8. Conclusion

My recommended solution is to keep EC2 instances private and
route outbound database traffic through NAT Gateways associated
with static Elastic IP addresses.

For high availability, I would deploy one NAT Gateway per AZ
and ask the third-party provider to allowlist both Elastic IPs.

I would enforce restricted egress, TLS, and Secrets Manager
access through an EC2 IAM role.
