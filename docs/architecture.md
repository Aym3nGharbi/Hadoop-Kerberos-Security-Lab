# Lab architecture

## Assessment environment

The original WebHDFS assessment used a Windows client and a Kali Linux server running Hadoop 3.0.0. The NameNode handled metadata requests and directed file-content access to the DataNode. The synthetic fixture's directory and file already used restrictive permissions. Reliable client identity was the control missing from that baseline.

## Autonomous environment

![Single-container Hadoop lab topology](../assets/architecture.svg)

The final offline image runs on amd64 Linux with Eclipse Adoptium OpenJDK 8. The original installer uses Podman to load the image and run one container. The container includes six service and storage components.

| Component | Role |
| --- | --- |
| NameNode | Maintains the HDFS namespace, checks permissions and ACLs, serves WebHDFS metadata requests and records audit events. |
| DataNode | Stores HDFS blocks. The build configures one replica and an HTTPS listener for the WebHDFS data path. |
| MIT Kerberos KDC | Issues tickets to the local lab identities and services. SPNEGO enables Kerberos authentication for WebHDFS. |
| Hadoop KMS | Authenticates via Kerberos and applies key-access policy for the AES-256 encryption zone. |
| HDFS volume | Preserves the namespace and blocks across container stops and starts. |
| Private secrets volume | Preserves the installation-specific Kerberos database, keytabs, TLS material and KMS key state. |

During installation, the initialization container has networking disabled and writes credentials to the private volume. The main container mounts both volumes. The encrypted fixture is seeded during first start, and the initialization marker is kept in the HDFS volume.

The installer maps the NameNode and DataNode HTTPS listeners, with default host ports 19871 and 19865. The [deployment instructions](../README.md#download--deploy-the-complete-lab) set the binding to loopback. HDFS RPC, the Kerberos KDC and Hadoop KMS are internal to the container. The autonomous verifier uses the internal service name and the local TLS trust file.
