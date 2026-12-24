/*
tf@main:~/tf/04/vpc-create/dev$ tf state list
module.myVPC.aws_internet_gateway.myIGW
module.myVPC.aws_route_table.myPubRT
module.myVPC.aws_route_table_association.myPubRTassoc
module.myVPC.aws_subnet.myPubSN
module.myVPC.aws_vpc.myVPC

- 여기서 moudle.myVPC는 생략!!!
tf@main:~/tf/04/vpc-create/dev$ tf state show module.myVPC.aws_vpc.myVPC
# module.myVPC.aws_vpc.myVPC:
resource "aws_vpc" "myVPC" {
    arn                                  = "arn:aws:ec2:us-east-2:428192323173:vpc/vpc-02ce2b39151585dbf"
    assign_generated_ipv6_cidr_block     = false
    cidr_block                           = "10.0.0.0/16"
    default_network_acl_id               = "acl-014fea8e7c7fa7da1"
    default_route_table_id               = "rtb-034ba98eb67f3ba94"
    default_security_group_id            = "sg-0fbac337641ddd8cf"
    dhcp_options_id                      = "dopt-03cad84ec80f83f97"
    enable_dns_hostnames                 = true
    enable_dns_support                   = true
    enable_network_address_usage_metrics = false
    id                                   = "vpc-02ce2b39151585dbf"
    instance_tenancy                     = "default"
    ipv6_association_id                  = null
    ipv6_cidr_block                      = null
    ipv6_cidr_block_network_border_group = null
    ipv6_ipam_pool_id                    = null
    ipv6_netmask_length                  = 0
    main_route_table_id                  = "rtb-034ba98eb67f3ba94"
    network_firewall_association         = []
    owner_id                             = "428192323173"
    region                               = "us-east-2"
    tags                                 = {
        "Name" = "myVPC"
    }
    tags_all                             = {
        "Name" = "myVPC"
    }
}
*/

output "vpc_id" {
  value = aws_vpc.myVPC.id
}

output "subnet_id" {
  value = aws_subnet.myPubSN.id
}