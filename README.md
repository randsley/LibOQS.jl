# LibOQS.jl

Julia bindings to [liboqs](https://github.com/open-quantum-safe/liboqs) from the
Open Quantum Safe project: post-quantum key encapsulation (ML-KEM, and others)
and signatures (ML-DSA, SLH-DSA, Falcon and others).

Documentation: [stable](https://randsley.github.io/LibOQS.jl/stable/) ·
[dev](https://randsley.github.io/LibOQS.jl/dev/)

> **Status: pre-release.** Not yet registered. It works with the registered
> `liboqs_jll` (liboqs 0.14.0) and 0.16.0. See [DEVELOPMENT.md](DEVELOPMENT.md).
>
> liboqs is a research and prototyping library. Its authors advise against
> relying on it in production environments; the same applies here.

## Usage

```julia
using LibOQS

# Key encapsulation
kem = KEM("ML-KEM-768")
pk, sk = keypair(kem)                 # sk::SecretBytes
ct, ss_sender = encapsulate(kem, pk)
ss_receiver = decapsulate(kem, ct, sk)
ss_sender == ss_receiver              # true (constant-time comparison)

# Signatures
sig = Signature("ML-DSA-65")
pk, sk = keypair(sig)
s = sign(sig, "hello", sk)
verify(sig, "hello", s, pk)           # true
s2 = sign(sig, "hello", sk; context = b"my-app")   # FIPS 204 context string

kem_algorithms()                      # what this build supports
sig_algorithms()
```

## Design

- `src/lib.jl`: raw `@ccall` bindings. It mirrors only the leading fields of
  `OQS_KEM` and `OQS_SIG`, which hold the lengths, so fields that liboqs adds
  later do not break it.
- Every buffer length is checked in Julia before calling C. liboqs trusts the
  lengths it is given.
- Secret keys and shared secrets are `SecretBytes`. They are wiped with
  `OQS_MEM_cleanse` on finalization or on `wipe!`. Copies you make with
  `LibOQS.bytes` are not wiped for you.
- Stateful signatures (XMSS, LMS) are not wrapped yet.

## Licence

MIT. liboqs is MIT, with some bundled components under their own licences.
