# Offline lab deployment

Use this workflow with the original, privately held delivery bundle. A complete installation requires an isolated amd64 Linux VM with Podman, Bash, gzip, GNU coreutils, iproute2 and enough disk space to load the 1.23 GB compressed image and hold its expanded layers and volumes. Run the original scripts from the directory containing the original image, manifest and wrapper scripts.

1. Verify the bundle against a known-good copy of its SHA-256 manifest. This repository provides a read-only [bundle verifier](../scripts/validation/verify-bundle.sh).

   ```bash
   bash scripts/validation/verify-bundle.sh "/path/to/private/bundle"
   ```

2. In the private bundle directory, install with loopback binding. The installer checks the manifest, imports the local image, creates two volumes, initializes secrets without networking and creates the main container.

   ```bash
   HADOOP_BIND_IP=127.0.0.1 bash install.sh
   ```

3. Start the lab, run the bundled verification and stop it after the session.

   ```bash
   bash start.sh
   bash verify.sh
   bash stop.sh
   ```

   Startup already invokes the original verifier when initialization completes. Run verification independently when you need to repeat it. The stop command preserves the volumes.

Use the same lab name across install, start, validation and stop. Keep the image and both volumes local. The default loopback host ports are 19871 and 19865. The original verifier runs inside the container and uses the internal service identity. For [the repository helper](validation.md#repeat-the-loopback-webhdfs-check), use your locally configured certificate name, trust file and Kerberos credential cache.

The original installer refuses to overwrite existing containers or volumes. A failed install can leave volumes behind and block a retry. Inspect those resources and decide whether to preserve them before retrying.

This review inspected the exported image and verified the private bundle on Windows with Git Bash. A clean start requires a working isolated Linux container runtime. The repository contains configuration fragments and test helpers. A build from source would require the original build inputs and a separate validation run.
