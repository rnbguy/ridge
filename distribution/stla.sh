# Match the native release with its immutable gh-pages deployment.
stla_version=1.37.0
stla_release=https://github.com/vjeux/stlaplus/releases/download/v$stla_version
stla_site=79cff67a6b61c102c16e1978ecf3cfcf980a111e
stla_wasm=3395df388f1818b98b578917d78e1df81f6a633bad483d0fa575a3da2625182f

# Archive digest for provisioning and executable digest for packaging.
stla_platform() {
  case "$1" in
    linux-x86_64)
      stla_archive=6dfbd57ed75ec8ca6d66978a7cf36c9b1531a06af4d3379bc27c2df0b5b28326
      stla_binary=fb05e800500e573c900d0da70699359905e5a16b9238f57b459573c026b113be ;;
    linux-arm64)
      stla_archive=1c9d495a094d0bf04eb3c13b59bbaf98b8a26dcfc3139ea796011c10187aea19
      stla_binary=a9bda9fe79588c0f5ad5a887a8ab11faa65abd93d013b5939ea8ce631056ca1c ;;
    macos-arm64)
      stla_archive=63c6ea7e0f2b49bccdca02c903098c643b0daaca8db3f6efaefd510ddf6c0757
      stla_binary=b48bc8d528202f08e8cc34bdb4789615ab1ff1cc7332ce7ab692584f65bb1702 ;;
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
