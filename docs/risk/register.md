# Risk Register

| ID | Threat | Asset | Impact | Likelihood | Risk Score | Treatment |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| R-01 | Unauthorized Namespace Deletion | K8s Cluster | 5 (High) | 2 (Low) | 10 | **Mitigate** (RBAC) |
| R-02 | Token Theft via Insecure App | Web Target | 4 (Med) | 5 (High) | 20 | **Avoid** (Patch) |

## Risk Treatment Plan
**R-02 Mitigation:** Implement a `NetworkPolicy` to restrict egress from the `target-apps` namespace to the Kubernetes API server.