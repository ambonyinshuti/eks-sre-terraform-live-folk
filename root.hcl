locals {

  provider_vars         = read_terragrunt_config(find_in_parent_folders("provider.hcl", "empty.hcl"), { locals = {} })
  tier_vars             = read_terragrunt_config(find_in_parent_folders("tier.hcl", "empty.hcl"), { locals = {} })
  project_vars          = read_terragrunt_config(find_in_parent_folders("project.hcl", "empty.hcl"), { locals = {} })
  region_vars           = read_terragrunt_config(find_in_parent_folders("region.hcl", "empty.hcl"), { locals = {} })
  env_vars              = read_terragrunt_config(find_in_parent_folders("env.hcl", "empty.hcl"), { locals = {} })
  stack_vars           = read_terragrunt_config(find_in_parent_folders("stack.hcl", "empty.hcl"), { locals = {} })
  component_vars        = read_terragrunt_config(find_in_parent_folders("component.hcl", "empty.hcl"), { locals = {} })

  def = merge(
    {
      enable_secrets = true
    },
    local.provider_vars.locals,
    local.tier_vars.locals,
    local.project_vars.locals,
    local.region_vars.locals,
    local.env_vars.locals,
    local.stack_vars.locals,
    local.component_vars.locals
  )

  # Default region
  rgn = try(local.def.rgn, "use1")
  region = try(local.def.region, "us-east-1")
  #Default tags
  default_tags = {
    provider_account     = local.def.provider_account
    Tier                 = local.def.tier
    Org                  = local.def.Org
    Owner                = local.def.Owner
    env                  = local.def.env
    environment          = local.def.env
    region               = local.region
    rgn                  = local.rgn
    ManagedBy            = "DevOps"
  } 

  convention-naming = "c9-${local.def.env}-${local.rgn}"

}

terraform {
  extra_arguments "managed_service_credentials" {
    commands = [
      "apply",
      "refresh",
      "import",
      "plan",
      "destroy"
    ]

  }
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite"
  contents  = <<EOF
terraform {

  backend "local" {
    path = "${path_relative_to_include()}/terraform.tfstate"
  }

}
EOF
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF

#########################
# Initialise AWS provider
#########################


%{if local.def.provider_name == "aws"}
provider "aws" {
  region = "${local.region}"
  max_retries = 5
  skip_credentials_validation = false
  skip_get_ec2_platforms = false
  skip_metadata_api_check = false
  skip_region_validation = false
  skip_requesting_account_id = false
  #profile = local.def.profile
}
%{endif}

%{if local.def.component == "eks"}
###########################
# Initialise helm provider
###########################
provider "helm" {
  kubernetes = {
    config_path = "~/.kube/config"
  }
}
%{endif}
EOF
}

inputs = merge(
  local.def,
  {
    default_tags              = local.default_tags,
  }
)
