# Match the native release with its immutable gh-pages deployment.
stla_version=1.36.0
stla_release=https://github.com/vjeux/stlaplus/releases/download/v$stla_version
stla_site=754ec3d131f196f118914cc2cea9d72aea38b443
stla_wasm=d7ec4f36523e1a82611f893de85c1241883679132c2fb6e01d444d343cf02911

# Archive digest for provisioning and executable digest for packaging.
stla_platform() {
  case "$1" in
    linux-x86_64)
      stla_archive=846b8744ec32af5e22fdfd0fdf78931e1b71b6e9a29ac19a0c901897183e9c00
      stla_binary=79931406731d9b730a2831e131b2ebbc2ccf6d20428172c86aec6aa228f663fe ;;
    linux-arm64)
      stla_archive=b75438aa59f4768d397a6529dc2f60773302cbd5e4434146383aac11d5c8792a
      stla_binary=5b2f28e1ef460b0a46daf36eeabbf34249784224aabb66dd312aad8a44428202 ;;
    macos-arm64)
      stla_archive=d5efefd710613de16c90f278c342cc6cc419130e18612a22dc2791fe94d8748d
      stla_binary=1729c5f105bbe8d5ae6bc2101358c3ff1e4a5dde75bb7791cdb4c97b3a39cb33 ;;
    *) echo "Unsupported sTLA+ platform $1" >&2; return 2 ;;
  esac
}

# Called in tools/ with the bootstrap's digest-checking fetch function.
stla_install() {
  stla_platform linux-x86_64
  fetch "$stla_release/stla-linux-x86_64.tar.gz" stla-linux-x86_64.tar.gz "$stla_archive"
  tar xf stla-linux-x86_64.tar.gz
  fetch "https://raw.githubusercontent.com/vjeux/stlaplus/$stla_site/check/stla.wasm.gz" ../web/stla.wasm.gz "$stla_wasm"
}
