# BinaryBuilder recipe for liboqs. Copy this file to `L/liboqs/build_tarballs.jl`
# in a fork of https://github.com/JuliaPackaging/Yggdrasil and open a PR there.
#
# Local test (needs Linux x86_64 or a working BinaryBuilder sandbox):
#   julia --project=@bb build_tarballs.jl --debug --verbose x86_64-linux-gnu
#   julia --project=@bb build_tarballs.jl --deploy=local x86_64-linux-gnu   # makes a dev'able liboqs_jll

using BinaryBuilder, Pkg

name    = "liboqs"
version = v"0.16.0"

sources = [
    GitSource("https://github.com/open-quantum-safe/liboqs.git",
              "5a1a854b0dc9f2141bdc771c555ee60c37950183"),  # tag 0.16.0
]

script = raw"""
cd ${WORKSPACE}/srcdir/liboqs

# OQS_DIST_BUILD=ON: runtime CPU-feature dispatch. Without it the binary is tuned
# to the build machine and can die with SIGILL on users' CPUs.
# OQS_USE_OPENSSL=OFF: no OpenSSL_jll dependency; liboqs uses its own SHA-3/AES
# and the OS random number generator.
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DOQS_BUILD_ONLY_LIB=ON \
    -DOQS_DIST_BUILD=ON \
    -DOQS_USE_OPENSSL=OFF
cmake --build build --parallel ${nproc}
cmake --install build

# liboqs is MIT overall, but bundled third-party code carries its own licences.
install_license LICENSE.txt
find src -iname 'LICENSE*' -type f | while read -r f; do
    dest="${prefix}/share/licenses/${SRC_NAME}/$(dirname "${f}" | tr '/' '_')_$(basename "${f}")"
    install -Dm644 "${f}" "${dest}"
done
"""

# Start from everything and prune what fails in CI. Likely trouble spots:
# Windows DLL exports, i686/armv6l/armv7l, powerpc64le, riscv64.
platforms = supported_platforms()

products = [
    LibraryProduct("liboqs", :liboqs),
]

dependencies = Dependency[]

build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies;
               julia_compat = "1.6", preferred_gcc_version = v"8")
