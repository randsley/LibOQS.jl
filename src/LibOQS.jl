"""
    LibOQS

Julia bindings to [liboqs](https://github.com/open-quantum-safe/liboqs), the Open
Quantum Safe library of post-quantum key-encapsulation mechanisms (KEMs) and
signature schemes.

```julia
using LibOQS
kem = KEM("ML-KEM-768")
pk, sk = keypair(kem)
ct, ss_sender = encapsulate(kem, pk)
ss_receiver = decapsulate(kem, ct, sk)
```

!!! warning
    liboqs itself advises against relying on it in production environments.
"""
module LibOQS

include("lib.jl")
using .Lib

export KEM, Signature, OQSError,
       keypair, encapsulate, decapsulate, verify,  # `sign` extends Base.sign
       kem_algorithms, sig_algorithms, liboqs_version,
       SecretBytes, wipe!

include("secret.jl")
include("kem.jl")
include("sig.jl")

"""
    OQSError(op::Symbol)

Thrown when a liboqs call returns a status other than `OQS_SUCCESS`.
"""
struct OQSError <: Exception
    op::Symbol
end
Base.showerror(io::IO, e::OQSError) = print(io, "OQSError: liboqs operation `", e.op, "` failed")

check(status, op::Symbol) = status == Lib.OQS_SUCCESS || throw(OQSError(op))

checklen(v, n, what) = length(v) == n ||
    throw(DimensionMismatch("$what must be $n bytes, got $(length(v))"))

"""
    liboqs_version() -> VersionNumber

Version of the loaded liboqs shared library.
"""
liboqs_version() = VersionNumber(unsafe_string(Lib.OQS_version()))

function __init__()
    Lib.OQS_init()
end

end # module
