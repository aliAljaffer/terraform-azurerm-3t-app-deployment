locals {
  subnets = {
    agw_subnet = {
      address_space      = "10.0.1.0/24"
      ingress            = ["80", "443"]
      ingress_source     = "Internet"
      egress             = ["80", "443", "3001"]
      egress_destination = ["frontend_subnet", "backend_subnet", "Internet"]
    }
    frontend_subnet = {
      address_space      = "10.0.2.0/24"
      ingress            = ["80", "443"]
      ingress_source     = "agw_subnet"
      egress             = []
      egress_destination = ["*"]
    }
    backend_subnet = {
      address_space      = "10.0.3.0/24"
      ingress            = ["3001"]
      ingress_source     = "agw_subnet"
      egress             = []
      egress_destination = ["*"]
    }
    db_subnet = {
      address_space      = "10.0.4.0/24"
      ingress            = ["1433"]
      ingress_source     = "backend_subnet"
      egress             = []
      egress_destination = ["*"]
    }
    AzureBastionSubnet = {
      address_space      = "10.0.5.0/24"
      ingress            = ["22"]
      ingress_source     = "Internet"
      egress             = ["22"]
      egress_destination = [] # Will be assigned to main vnet in code
    }
  }
  additional_ingress_rules = {
    frontend_subnet = [
      {
        port   = "22"
        source = "AzureBastionSubnet"
      }
    ]
    backend_subnet = [
      {
        port   = "22"
        source = "AzureBastionSubnet"
      }
    ]
  }

  subnet_cidrs = {
    for key, subnet in local.subnets : key => subnet.address_space
  }
  ports = {
    80   = "http"
    1433 = "mssql"
    443  = "https"
    22   = "ssh"
    3001 = "api"
  }
  sonarqube_port = 9000
}
