# Development plan

## 1. Get `liboqs_jll` into Yggdrasil

1. Fork <https://github.com/JuliaPackaging/Yggdrasil>.
2. Copy `yggdrasil/L/liboqs/build_tarballs.jl` from this repository to
   `L/liboqs/build_tarballs.jl` in the fork.
3. Test locally on Linux:
   ```bash
   julia -e 'using Pkg; Pkg.activate("bb"; shared=true); Pkg.add("BinaryBuilder")'
   cd L/liboqs
   julia --project=@bb build_tarballs.jl --debug --verbose x86_64-linux-gnu
   ```
4. Open the PR. Yggdrasil CI builds every platform. Remove the ones that fail,
   or turn off the algorithms that fail on them with `-DOQS_ENABLE_KEM_<alg>=OFF`.
5. When the PR is merged, `liboqs_jll` is registered automatically. Replace the
   placeholder UUID for `liboqs_jll` in `Project.toml` with the real one.

## 2. Develop the wrapper before the JLL is registered

Build a JLL locally and `dev` it:

```bash
julia --project=@bb build_tarballs.jl --deploy=local x86_64-linux-gnu
```

This writes `~/.julia/dev/liboqs_jll`. Then:

```julia
using Pkg
Pkg.activate(".")
Pkg.develop(path = joinpath(DEPOT_PATH[1], "dev", "liboqs_jll"))
Pkg.test()
```

Set the UUID in `Project.toml` to the one in the generated
`~/.julia/dev/liboqs_jll/Project.toml`.

## 3. Bumping liboqs

1. Update `version` and the commit hash in the Yggdrasil recipe.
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
