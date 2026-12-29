# Notes for extracting files

1. Download the archives from the Firebird site to `~/Downloads`
2. Update property `firebird.version` to the full Firebird version (e.g. `5.0.4.1812-0`)
3. Update the version (e.g. `mvn versions:set -DnewVersion=5.0.4.0-SNAPSHOT`)`
4. See also `deploy.md` 

TODO: Consider automating steps 3 and 4 as well, and maybe step 1.
TODO: Step 3 might be eliminated by not committing the binaries to git, and instead taking them from staging directly

NOTE: The following notes are retained for historic reasons and reference purposes.

In the examples below, the following placeholders are used:

- `<version>` - Full Firebird version (e.g. `5.0.4.1812-0`)
- `<architecture>` - CPU architecture (e.g. `x64`)
- `<short-version>` - Short Firebird version (e.g. `5.0.4`)

## Setup staging directories

```bash
mkdir -p staging/{darwin-aarch64,linux-aarch64,linux-arm,linux-x86,linux-x86-64,win32-x86,win32-x86-64}
mkdir -p staging/tmp/darwin-aarch64
```

## Windows

1. `unzip ~/Downloads/Firebird-<version>-windows-x86.zip fbclient.dll -d staging/win32-x86`
2. `unzip ~/Downloads/Firebird-5.0.5.2084-0-windows-x64.zip fbclient.dll -d staging/win32-x86-64`

## macOS

1. `7z e -o./staging/tmp/darwin-aarch64  ~/Downloads/Firebird-<version>-macos-arm64.pkg Firebird.pkg/Payload`
2. `gunzip -c ./staging/tmp/macos-aarch64/Payload | cpio -id -D ./staging/tmp/macos-aarch64 "**/lib/libfbclient.dylib"`
3. `find ./staging/tmp/macos-aarch64/ -name 'libfbclient.dylib' -type f -exec cp {} ./staging/darwin-aarch64/ \;`

## Linux

1. Use 
   ```
   tar -zxOf Firebird-<version>-linux-<architecture>.tar.gz --no-anchored buildroot.tar.gz | \
     tar -zxOf - ./opt/firebird/lib/libfbclient.so.<short-version> > ./staging/linux-<jna-arch>/libfbclient.so`
   ```
2. Take resulting `libfbclient.so`

