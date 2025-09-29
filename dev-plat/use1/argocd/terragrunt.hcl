include "root" {
  path = find_in_parent_folders()
  expose = true
}

terraform {
  source = "../../../sre-terraform-modules/argocd"
}

inputs = {
  name          = "argocd"
  namespace     = "argocd"
  chart_version = "6.7.12"
}




