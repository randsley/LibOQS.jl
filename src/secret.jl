"""
    SecretBytes

Holds secret key material or a shared secret. The buffer is overwritten with
`OQS_MEM_cleanse` when the object is finalized, or right away by [`wipe!`](@ref).

It is deliberately not an `AbstractVector`, so secrets are not copied by
accident. Use `bytes(s)` when you must have a plain `Vector{UInt8}`; that copy
is *not* wiped for you.

Comparison with `==` is constant-time in the contents (lengths are not secret).
"""
mutable struct SecretBytes
    data::Vector{UInt8}
    function SecretBytes(n::Integer)
        s = new(zeros(UInt8, n))
        finalizer(wipe!, s)
    end
end

"""
    SecretBytes(v::AbstractVector{UInt8})

Copy `v` into a new `SecretBytes`, e.g. to load a stored secret key. The
caller remains responsible for wiping `v`.
"""
function SecretBytes(v::AbstractVector{UInt8})
    s = SecretBytes(length(v))
    copyto!(s.data, v)
    s
end

"""
    wipe!(s::SecretBytes)

Overwrite the secret with zeros now. Returns `s`.
"""
function wipe!(s::SecretBytes)
    isempty(s.data) || Lib.OQS_MEM_cleanse(s.data, length(s.data))
    s
end

Base.length(s::SecretBytes) = length(s.data)

"""
    bytes(s::SecretBytes) -> Vector{UInt8}

Return a copy of the secret bytes. The copy is not wiped automatically.
"""
bytes(s::SecretBytes) = copy(s.data)

function Base.:(==)(a::SecretBytes, b::SecretBytes)
    length(a.data) == length(b.data) || return false
    acc = 0x00
    @inbounds for i in eachindex(a.data, b.data)
        acc |= a.data[i] ⊻ b.data[i]
    end
    acc == 0x00
end

Base.show(io::IO, s::SecretBytes) = print(io, "SecretBytes(", length(s), " bytes, redacted)")
