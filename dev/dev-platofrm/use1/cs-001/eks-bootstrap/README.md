## Description

This folder contains the terraform files needed to bootstrap ArgoCD.
- First one to run is argocd-deploy. This deploys ArgoCD.
- Second one is argocd-apps. This deploys an ArgoCD app that bootstraps the cluster: deploy all needed middleware.
Those 2 terraforms are to be used only at bootstrap of the cluster. 
The lifecycle of those objects is to be managed within EKS, with ArgoCD.
