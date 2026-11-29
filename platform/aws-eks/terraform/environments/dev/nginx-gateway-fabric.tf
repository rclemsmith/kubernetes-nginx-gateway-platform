
locals {
  ngf_release_name = "ngf"
  ngf_namespace    = "nginx-gateway"
  ngf_chart_version = "2.9.1"
}

resource "helm_release" "nginx_gateway_fabric" {
  name       = local.ngf_release_name
  namespace  = local.ngf_namespace

  repository = "oci://ghcr.io/nginx/charts"
  chart      = "nginx-gateway-fabric"
  version    = local.ngf_chart_version

  create_namespace = true

  # Wait for the controller deployment to become ready.
  wait    = true
  timeout = 600

  # Roll back an unsuccessful installation.
  atomic = true

  cleanup_on_fail = true

  depends_on = [
    kubectl_manifest.gateway_api_crds,
    kubectl_manifest.gateway_api_other
  ]
}
