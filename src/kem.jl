"""
    KEM(name::AbstractString)

A key-encapsulation mechanism, e.g. `KEM("ML-KEM-768")`. See
[`kem_algorithms`](@ref) for the names enabled in this build.

Fields of interest are available as properties: `name`, `version`,
`nist_level`, `ind_cca`, `length_public_key`, `length_secret_key`,
`length_ciphertext`, `length_shared_secret`.
"""
mutable struct KEM
    ptr::Ptr{Lib.OQS_KEM}
    name::String
    function KEM(name::AbstractString)
        p = Lib.OQS_KEM_new(name)
        p == C_NULL && throw(ArgumentError("KEM \"$name\" is unknown or not enabled in this liboqs build"))
        finalizer(new(p, String(name))) do k
            Lib.OQS_KEM_free(k.ptr)
            k.ptr = C_NULL
        end
    end
end

function details(k::KEM)
    k.ptr == C_NULL && throw(ArgumentError("KEM object has been freed"))
    unsafe_load(k.ptr)
end

function Base.getproperty(k::KEM, s::Symbol)
    s in (:ptr, :name) && return getfield(k, s)
    d = details(k)
    s === :version && return unsafe_string(d.alg_version)
    s === :nist_level && return Int(d.claimed_nist_level)
    s === :ind_cca && return d.ind_cca
    s in (:length_public_key, :length_secret_key, :length_ciphertext, :length_shared_secret) &&
        return Int(getfield(d, s))
    error("type KEM has no property $s")
end
Base.propertynames(::KEM) = (:name, :version, :nist_level, :ind_cca, :length_public_key,
                             :length_secret_key, :length_ciphertext, :length_shared_secret)

Base.show(io::IO, k::KEM) = print(io, "KEM(\"", k.name, "\")")

"""
    keypair(kem::KEM) -> (public_key::Vector{UInt8}, secret_key::SecretBytes)
"""
function keypair(k::KEM)
    d = details(k)
    pk = Vector{UInt8}(undef, d.length_public_key)
    sk = SecretBytes(d.length_secret_key)
    GC.@preserve k check(Lib.OQS_KEM_keypair(k.ptr, pk, sk.data), :kem_keypair)
    pk, sk
end

"""
    encapsulate(kem::KEM, public_key) -> (ciphertext::Vector{UInt8}, shared_secret::SecretBytes)
"""
function encapsulate(k::KEM, pk::AbstractVector{UInt8})
    d = details(k)
    pk = convert(Vector{UInt8}, pk)
    checklen(pk, d.length_public_key, "public key")
    ct = Vector{UInt8}(undef, d.length_ciphertext)
    ss = SecretBytes(d.length_shared_secret)
    GC.@preserve k check(Lib.OQS_KEM_encaps(k.ptr, ct, ss.data, pk), :kem_encaps)
    ct, ss
end

"""
    decapsulate(kem::KEM, ciphertext, secret_key::SecretBytes) -> SecretBytes

For ML-KEM a tampered ciphertext does not raise an error: implicit rejection
returns a pseudorandom shared secret that will not match the sender's.
"""
function decapsulate(k::KEM, ct::AbstractVector{UInt8}, sk::SecretBytes)
    d = details(k)
    ct = convert(Vector{UInt8}, ct)
    checklen(ct, d.length_ciphertext, "ciphertext")
    checklen(sk, d.length_secret_key, "secret key")
    ss = SecretBytes(d.length_shared_secret)
    GC.@preserve k sk check(Lib.OQS_KEM_decaps(k.ptr, ss.data, ct, sk.data), :kem_decaps)
    ss
end

"""
    kem_algorithms(; enabled_only = true) -> Vector{String}

Names of the KEMs liboqs knows about (by default, only those enabled in this build).
"""
function kem_algorithms(; enabled_only::Bool = true)
    names = [unsafe_string(Lib.OQS_KEM_alg_identifier(i)) for i in 0:Lib.OQS_KEM_alg_count()-1]
    enabled_only ? filter(n -> Lib.OQS_KEM_alg_is_enabled(n) == 1, names) : names
end
