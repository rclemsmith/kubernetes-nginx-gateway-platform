# Architecture

The initial implementation targets AWS EKS.

Traffic flow:
Client -> AWS Load Balancer -> NGINX Gateway Fabric -> Gateway API
HTTPRoute -> Application Services

Future platform targets: Azure AKS and Google GKE.
