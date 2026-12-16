# Lab architecture

![Single-container Hadoop lab topology](../assets/architecture.svg)

The final offline package contains an amd64 Linux image with Hadoop 3.0.0 and Eclipse Adoptium OpenJDK 8. Podman runs one container with the NameNode, one DataNode, the MIT Kerberos KDC and Hadoop KMS. Archived XML and startup scripts establish the topology. The Docker-format archive is the delivery format. Podman is the runtime used by the final installer.

| Component | Observed behavior |
| --- | --- |
| NameNode | Manages namespace metadata and permissions. Handles the WebHDFS metadata request and records HDFS audit events. |
| DataNode | Stores HDFS blocks and exposes an HTTPS listener used by the WebHDFS data path. The image configures a replication factor of one. |
| Kerberos KDC | Issues tickets for the lab realm. Hadoop uses service principals and local keytabs, and WebHDFS negotiates Kerberos via SPNEGO. |
| Hadoop KMS | Runs inside the container with Kerberos authentication and configured key permissions. Supplies encryption-zone keys to authorized clients. |
| HDFS state volume | Persists namespace metadata and blocks across stopped and started containers. |
| Private state volume | Persists installation-generated Kerberos databases and keytabs, TLS material and KMS state. |

The original installer runs credential initialization in a temporary container with networking disabled. The main container mounts both volumes and publishes only the NameNode and DataNode HTTPS listeners. HDFS RPC, the KDC and KMS have no host port mappings. The original installer can select a private VM address automatically. The [deployment guide](deployment.md) explicitly binds the published ports to loopback.

The historical verification ran from inside the container. Host-side client enrollment and the DataNode redirect depend on name resolution, certificates and the actual listener mapping. Those paths need separate validation.
