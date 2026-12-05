"""
    LibOQS.Lib

Raw `ccall` bindings to liboqs (checked against liboqs 0.14.0 and 0.16.0 headers).

Only the *leading* fields of `OQS_KEM` / `OQS_SIG` are mirrored. Julia never
allocates these structs, it only reads them through pointers returned by
liboqs, so a prefix is enough and stays valid when liboqs appends fields
(it added seeds and `*_derand` function pointers after these in 0.11–0.14).
`test/runtests.jl` checks the prefix against known ML-KEM/ML-DSA sizes.
"""
module Lib

using liboqs_jll: liboqs

const OQS_STATUS = Cint
const OQS_ERROR = Cint(-1)
const OQS_SUCCESS = Cint(0)
const OQS_EXTERNAL_LIB_ERROR_OPENSSL = Cint(50)

# typedef struct OQS_KEM { ... } — leading fields only.
struct OQS_KEM
    method_name::Cstring
    alg_version::Cstring
    claimed_nist_level::UInt8
    ind_cca::Bool
    length_public_key::Csize_t
    length_secret_key::Csize_t
    length_ciphertext::Csize_t
    length_shared_secret::Csize_t
end

# typedef struct OQS_SIG { ... } — leading fields only.
struct OQS_SIG
    method_name::Cstring
    alg_version::Cstring
    claimed_nist_level::UInt8
    euf_cma::Bool
    suf_cma::Bool
    sig_with_ctx_support::Bool
    length_public_key::Csize_t
    length_secret_key::Csize_t
    length_signature::Csize_t
end

# --- common -----------------------------------------------------------------
OQS_init() = @ccall liboqs.OQS_init()::Cvoid
OQS_destroy() = @ccall liboqs.OQS_destroy()::Cvoid
OQS_version() = @ccall liboqs.OQS_version()::Cstring
OQS_MEM_cleanse(ptr, len) = @ccall liboqs.OQS_MEM_cleanse(ptr::Ptr{Cvoid}, len::Csize_t)::Cvoid
OQS_randombytes(buf, len) = @ccall liboqs.OQS_randombytes(buf::Ptr{UInt8}, len::Csize_t)::Cvoid
OQS_randombytes_custom_algorithm(fptr) =
    @ccall liboqs.OQS_randombytes_custom_algorithm(fptr::Ptr{Cvoid})::Cvoid

# --- KEM --------------------------------------------------------------------
OQS_KEM_alg_count() = @ccall liboqs.OQS_KEM_alg_count()::Cint
OQS_KEM_alg_identifier(i) = @ccall liboqs.OQS_KEM_alg_identifier(i::Csize_t)::Cstring
OQS_KEM_alg_is_enabled(name) = @ccall liboqs.OQS_KEM_alg_is_enabled(name::Cstring)::Cint
OQS_KEM_new(name) = @ccall liboqs.OQS_KEM_new(name::Cstring)::Ptr{OQS_KEM}
OQS_KEM_free(kem) = @ccall liboqs.OQS_KEM_free(kem::Ptr{OQS_KEM})::Cvoid
OQS_KEM_keypair(kem, pk, sk) =
    @ccall liboqs.OQS_KEM_keypair(kem::Ptr{OQS_KEM}, pk::Ptr{UInt8}, sk::Ptr{UInt8})::OQS_STATUS
OQS_KEM_encaps(kem, ct, ss, pk) =
    @ccall liboqs.OQS_KEM_encaps(kem::Ptr{OQS_KEM}, ct::Ptr{UInt8}, ss::Ptr{UInt8},
                                 pk::Ptr{UInt8})::OQS_STATUS
OQS_KEM_decaps(kem, ss, ct, sk) =
    @ccall liboqs.OQS_KEM_decaps(kem::Ptr{OQS_KEM}, ss::Ptr{UInt8}, ct::Ptr{UInt8},
                                 sk::Ptr{UInt8})::OQS_STATUS

# --- Signatures -------------------------------------------------------------
OQS_SIG_alg_count() = @ccall liboqs.OQS_SIG_alg_count()::Cint
OQS_SIG_alg_identifier(i) = @ccall liboqs.OQS_SIG_alg_identifier(i::Csize_t)::Cstring
OQS_SIG_alg_is_enabled(name) = @ccall liboqs.OQS_SIG_alg_is_enabled(name::Cstring)::Cint
OQS_SIG_new(name) = @ccall liboqs.OQS_SIG_new(name::Cstring)::Ptr{OQS_SIG}
OQS_SIG_free(sig) = @ccall liboqs.OQS_SIG_free(sig::Ptr{OQS_SIG})::Cvoid
OQS_SIG_keypair(sig, pk, sk) =
    @ccall liboqs.OQS_SIG_keypair(sig::Ptr{OQS_SIG}, pk::Ptr{UInt8}, sk::Ptr{UInt8})::OQS_STATUS
OQS_SIG_sign(sig, s, slen, m, mlen, sk) =
    @ccall liboqs.OQS_SIG_sign(sig::Ptr{OQS_SIG}, s::Ptr{UInt8}, slen::Ref{Csize_t},
                               m::Ptr{UInt8}, mlen::Csize_t, sk::Ptr{UInt8})::OQS_STATUS
OQS_SIG_sign_with_ctx_str(sig, s, slen, m, mlen, ctx, ctxlen, sk) =
    @ccall liboqs.OQS_SIG_sign_with_ctx_str(sig::Ptr{OQS_SIG}, s::Ptr{UInt8}, slen::Ref{Csize_t},
                                            m::Ptr{UInt8}, mlen::Csize_t,
                                            ctx::Ptr{UInt8}, ctxlen::Csize_t,
                                            sk::Ptr{UInt8})::OQS_STATUS
OQS_SIG_verify(sig, m, mlen, s, slen, pk) =
    @ccall liboqs.OQS_SIG_verify(sig::Ptr{OQS_SIG}, m::Ptr{UInt8}, mlen::Csize_t,
                                 s::Ptr{UInt8}, slen::Csize_t, pk::Ptr{UInt8})::OQS_STATUS
OQS_SIG_verify_with_ctx_str(sig, m, mlen, s, slen, ctx, ctxlen, pk) =
    @ccall liboqs.OQS_SIG_verify_with_ctx_str(sig::Ptr{OQS_SIG}, m::Ptr{UInt8}, mlen::Csize_t,
                                              s::Ptr{UInt8}, slen::Csize_t,
                                              ctx::Ptr{UInt8}, ctxlen::Csize_t,
                                              pk::Ptr{UInt8})::OQS_STATUS

end # module Lib
