include "root" {
  path = find_in_parent_folders("root.hcl")
  expose = true
}

include "modules" {
  path = find_in_parent_folders("_common/modules.hcl")
  expose = true
}

inputs = {
  name          = "argocd"
  namespace     = "argocd"
  chart_version = "8.5.6"
  list_vars = ["{ server: { autoscaling: { enabled: true } } }"]
}




