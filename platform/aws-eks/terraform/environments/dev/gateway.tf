resource "kubectl_manifest" "platform_gateway" {
  manifest = yamldecode(
    file("${path.module}/manifests/gateway/platform-gateway.yaml")
  )

  depends_on = [
    helm_release.nginx_gateway_fabric,
    kubectl_manifest.gateway_api_crds,
    kubectl_manifest.gateway_api_other
  ]
}