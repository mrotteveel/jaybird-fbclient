Deploying
=========

NOTE: The current implementation assumes running on Linux with at least the following tools available:

- `mvn` (Maven, recent version like 3.10.3)
- `7z` (7zip)
- `unzip`
- `gunzip`
- `tar`
- `cpio` (GNU cpio)

1. Download the latest versions of the Firebird release archives (to `$HOME/Downloads`)

2. Update the artifact version with

   ```
   mvn versions:set -DnewVersion=5.0.4.0
   ```
   
   Where the first 3 digits are the Firebird version, and the fourth the release
of the `org.firebirdsql.jdbc:fbclient` version for that Firebird version.

3. Update the property `firebird.version` in the `pom.xml` to the full Firebird version (e.g. 
   `5.0.4.1812-0`)

   CAUTION: The current implementation assumes that all releases have the exact same version; this
   assumption might not hold if an installer needs to be rebuilt (and receives `5.0.4.1812-1` or 
   even `5.0.4.1813-0`). This may require changes to `get-libraries.sh` and possibly `pom.xml`. 

4. Commit all changes and create a signed tag using

    ```
    git tag -s v5.0.4.0 -m 'jaybird-fbclient 5.0.4.0'
    ```
5. Push tag using

    ```
    git push origin v3.0.4.0
    ```

6. To deploy to Maven use

    ```
    mvn clean deploy
    ```
   
7. Go to <https://central.sonatype.com/publishing/deployments> and click "Publish".

This requires the proper Sonatype credentials to be set in userhome/.m2/settings.xml.

See <https://central.sonatype.org/publish/publish-portal-maven/> for details.
 