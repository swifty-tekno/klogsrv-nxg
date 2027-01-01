#!/usr/bin/env bash
set -euo pipefail

platform="${1:-all}"
case "$platform" in
  all) platforms="ps4 ps5" ;;
  ps4|ps5) platforms="$platform" ;;
  *)
    printf 'Unsupported platform: %s (choose all, ps4, or ps5)\n' "$platform" >&2
    exit 2
    ;;
esac

sdk_dir=/tmp/sdk-nxg
git clone --depth 1 --branch main https://github.com/ps-payload-dev/sdk-nxg.git "$sdk_dir"
printf 'Using sdk-nxg revision %s\n' "$(git -C "$sdk_dir" rev-parse --short HEAD)"

# The SDK has extensionless shell scripts whose checked-in CRLF endings break
# their shebangs in Linux containers.
sed -i 's/\r$//' "$sdk_dir"/host/bin/*
git config --global --add safe.directory /src

for console in $platforms; do
  sdk_path="/opt/ps-payload-sdk/$console"
  make -C "$sdk_dir" "$console" clean install \
    "DESTDIR=$sdk_path" LLVM_CONFIG=llvm-config-19 NO_SETENV=1

  if [ "$console" = ps4 ]; then
    make -C /src PLATFORM=ps4 clean all "PS4_PAYLOAD_SDK=$sdk_path"
    file /src/build/ps4/klogsrv_nxg-ps4.elf /src/build/ps4/klogsrv_nxg-ps4.bin
    llvm-readelf-19 -h /src/build/ps4/klogsrv_nxg-ps4.elf
  else
    make -C /src PLATFORM=ps5 clean all "PS5_PAYLOAD_SDK=$sdk_path"
    file /src/build/ps5/klogsrv_nxg-ps5.elf
    llvm-readelf-19 -h /src/build/ps5/klogsrv_nxg-ps5.elf
  fi
done
