
locals {
  gateway_api_crds = provider::kubectl::manifest_decode_multi(
    file("${path.module}/manifests/gateway-api/gateway-api-standard.yaml")
  )

  gateway_api_crds_grouped = {
    for crd in local.gateway_api_crds :
    crd.metadata.name => crd...
  }

  gateway_api_crds_by_name = {
    for name, crds in local.gateway_api_crds_grouped :
    name => crds[0]
  }
}

resource "kubectl_manifest" "gateway_api_crds" {
  for_each = local.gateway_api_crds_by_name

  manifest = each.value

  wait = {
    conditions = [
      {
        type   = "Established"
        status = "True"
      }
    ]
  }
}
