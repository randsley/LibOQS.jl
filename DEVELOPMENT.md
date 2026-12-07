# Development plan

## 1. `liboqs_jll` in Yggdrasil

The recipe lives upstream at
[`L/liboqs/build_tarballs.jl`](https://github.com/JuliaPackaging/Yggdrasil/blob/master/L/liboqs/build_tarballs.jl)
in Yggdrasil. General has `liboqs_jll` 0.14.0+0 and 0.16.0+0 (UUID
`f73f08d5-36d9-596d-acf6-d5a4dbccad08`, needs Julia ≥ 1.10); the 0.16.0 update
was Yggdrasil PR #15969. LibOQS.jl supports both.

To change the recipe:

1. Fork <https://github.com/JuliaPackaging/Yggdrasil> and edit `L/liboqs/build_tarballs.jl`,
   following its `AGENTS.md`: pin the commit the release tag points to, and pass the
   tag too (`GitSource(url, hash; tag = "$(version)")`; liboqs tags have no `v`).
2. Test locally. On macOS this needs Docker Desktop running:
   ```bash
   julia -e 'using Pkg; Pkg.activate("bb"; shared=true); Pkg.add("BinaryBuilder")'
   cd L/liboqs
   BINARYBUILDER_RUNNER=docker BINARYBUILDER_AUTOMATIC_APPLE=true \
     julia --project=@bb build_tarballs.jl --debug --verbose x86_64-linux-gnu
   ```
3. Open the PR. Yggdrasil CI builds every platform. Remove the ones that fail,
   or turn off the algorithms that fail on them with `-DOQS_ENABLE_KEM_<alg>=OFF`.
4. When it is merged, the new `liboqs_jll` is registered automatically.

## 2. Develop against an unreleased liboqs

Build a JLL locally (`--deploy=local` writes `~/.julia/dev/liboqs_jll`) and
`dev` it:

```bash
julia --project=@bb build_tarballs.jl --deploy=local x86_64-linux-gnu
```

```julia
using Pkg
Pkg.activate(".")
Pkg.develop(path = joinpath(DEPOT_PATH[1], "dev", "liboqs_jll"))
Pkg.test()
```

Without BinaryBuilder, build liboqs with cmake and develop a stand-in package
named `liboqs_jll`, with the real UUID above, whose module defines
`const liboqs = "/path/to/liboqs.dylib"`. The all-zero UUID does not work as a
placeholder: Julia reads it as "no UUID".

## 3. Bumping liboqs

1. Update the upstream Yggdrasil recipe (`version`, commit hash and `tag`) as in §1.
2. Compare `typedef struct OQS_KEM` / `OQS_SIG` in `src/kem/kem.h` and
   `src/sig/sig.h` with the prefix structs in `src/lib.jl`.
3. Update `[compat] liboqs_jll` and run the tests (`struct prefix layout`
   checks the result).

## 4. Release

- Add Documenter docs (`docs/`) and an API page.
- Register with `@JuliaRegistrator register` on a commit.
- Optionally ask the OQS project to list LibOQS.jl next to its other language
  wrappers.

## Open items

- Known-answer tests. liboqs does not export its NIST DRBG from the shared
  library. To run KATs we need either a Julia AES-256 CTR_DRBG passed in through
  `OQS_randombytes_custom_algorithm`, or the `*_derand` entry points (these
  would need the full struct, or new exported functions upstream).
- Stateful signatures (`OQS_SIG_STFL_*`).
- Key serialisation helpers that avoid unwiped copies.
