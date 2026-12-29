#!/bin/bash
# Usage: get-libraries <version>
#   where: <version> full version info (e.g. 5.0.5.2084-0)
#
# This script assumes that the necessary archives have already been download from the Firebird site,
# and are available in $HOME/Downloads.

# Argument validation check
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <version>" >&2
    echo "  where: <version> full version info (e.g. 5.0.5.2084-0)" >&2
    exit 1
fi

downloadDir="$HOME/Downloads"
stagingRoot="target/generated-resources/libs"
tmpRoot="target/tmp/libs"
version="$1"
echo "Extracting fbclient libraries for Firebird version $version"

if [[ "$version" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\..*$ ]]; then
  shortVersion="${BASH_REMATCH[1]}"
  echo "Derived short version $shortVersion from $version"
else
  echo "Could not extract short version (major.minor.variant) from $version" >&2
  exit 1
fi

# Clean out staging root
if [ -e "$stagingRoot" ]; then
  echo "Deleting files from $stagingRoot"
  rm -rf "./$stagingRoot"
fi

# Extracting Windows

# key: JNA architecture; value: Firebird architecture
declare -A windowsVariants=( [x86]=x86 ["x86-64"]=x64 )
for jnaArch in "${!windowsVariants[@]}"; do
  fbArch="${windowsVariants[$jnaArch]}"
  archiveFile="$downloadDir/Firebird-$version-windows-$fbArch.zip"
  if [ -f "$archiveFile" ]; then
    stagingDir="$stagingRoot/win32-$jnaArch"
    echo "Extracting fbclient from $archiveFile to $stagingDir"
    mkdir -p "$stagingDir"
    unzip "$archiveFile" fbclient.dll -d "./$stagingDir"
    if [ ! -f "$stagingDir/fbclient.dll" ]; then
      echo "Could not extract fbclient for $archiveFile" >&2
    fi
  else
    echo "Could not find $archiveFile (maybe not downloaded or version is incorrect)" >&2
  fi
done

# Extracting macOS aarch64

archiveFile="$downloadDir/Firebird-$version-macos-arm64.pkg"
if [ -f "$archiveFile" ]; then
  stagingDir="$stagingRoot/darwin-aarch64"
  stagingTmpDir="$tmpRoot/darwin-aarch64"
  echo "Extracting fbclient from $archiveFile to $stagingDir"
  mkdir -p "$stagingDir" "$stagingTmpDir"
  7z e -o"$stagingTmpDir" "$archiveFile" Firebird.pkg/Payload
  gunzip -c "$stagingTmpDir/Payload" | cpio -id -D "$stagingTmpDir" "**/lib/libfbclient.dylib"
  find "$stagingTmpDir" -name 'libfbclient.dylib' -type f -exec cp {} "${stagingDir}" \;
  if [ ! -f "$stagingDir/libfbclient.dylib" ]; then
    echo "Could not extract fbclient for $archiveFile" >&2
  else
    rm -rf "./$stagingTmpDir"
  fi
else
  echo "Could not find $archiveFile (maybe not downloaded or version is incorrect)" >&2
fi

# Extracting Linux

# key: JNA architecture; value: Firebird architecture
declare -A linuxVariants=( [aarch64]=arm64 [arm]=arm32 [x86]=x86 ["x86-64"]=x64 )
for jnaArch in "${!linuxVariants[@]}"; do
  fbArch="${linuxVariants[$jnaArch]}"
  archiveFile="$downloadDir/Firebird-$version-linux-$fbArch.tar.gz"
  if [ -f "$archiveFile" ]; then
    stagingDir="$stagingRoot/linux-$jnaArch"
    echo "Extracting fbclient from $archiveFile to $stagingDir"
    mkdir -p "$stagingDir"
    tar -zxOf "$archiveFile" --no-anchored buildroot.tar.gz | \
      tar -zxOf - "./opt/firebird/lib/libfbclient.so.$shortVersion" > "$stagingDir/libfbclient.so"
    if [ ! -f "$stagingDir/libfbclient.so" ]; then
      echo "Could not extract fbclient for $archiveFile" >&2
    fi
  else
    echo "Could not find $archiveFile (maybe not downloaded or version is incorrect)"
  fi
done

# Remove staging/tmp if it's empty
#
# Might not be empty if errors occurred during extraction for macOS (darwin).

rmdir --ignore-fail-on-non-empty "./$tmpRoot"

expectedLibs=( "darwin-aarch64/libfbclient.dylib" "linux-aarch64/libfbclient.so" "linux-arm/libfbclient.so"
  "linux-x86/libfbclient.so" "linux-x86-64/libfbclient.so" "win32-x86/fbclient.dll" "win32-x86-64/fbclient.dll" )

libsMissing=false

for expectedLib in "${expectedLibs[@]}"; do
  if [ ! -f "$stagingRoot/$expectedLib" ]; then
    echo "Missing library $expectedLib" >&2
    libsMissing=true
  fi
done

if [ "$libsMissing" = true ]; then
  echo "One or more expected libraries where missing" >&2
  exit 1
fi