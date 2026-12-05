# LibOQS.jl

```@docs
LibOQS
KEM
keypair
encapsulate
decapsulate
Signature
sign(::Signature, ::AbstractVector{UInt8}, ::SecretBytes)
verify
kem_algorithms
sig_algorithms
SecretBytes
wipe!
LibOQS.bytes
OQSError
liboqs_version
```

## Low-level bindings

```@docs
LibOQS.Lib
```
