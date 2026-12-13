# Local Swift-only configuration, appended to qwen4_family.py in the Swift image.
# Keep the released catalog keys and their tested engine path. The local GGUF
# is accepted by the upstream own-file path; no upstream checksum is disabled.
import os as _swift_os
_swift_quant = _swift_os.environ.get("STRATA_MODEL_QUANT", "")
_swift_ple = _swift_os.environ.get("STRATA_PLE_QUANT", "")
_swift_slots = {"Q4_K_S": "UD-Q4_K_XL", "Q4_K_M": "UD-Q4_K_XL",
                "Q4_K_XL": "UD-Q4_K_XL", "IQ4_XS": "UD-IQ4_XS"}
if _swift_quant in _swift_slots and _swift_ple in GGUF_PLE_SHARDS:
    GGUF_QUANTS[_swift_slots[_swift_quant]]["ple"] = _swift_ple

# Embedded mode uses the existing upstream blk.40 preparation path even for UD.
# Keep the selected expert format in the runtime name to isolate drafter caches.
_swift_mtp_source = _swift_os.environ.get("STRATA_MTP_SOURCE", "embedded")
_swift_mtp_experts = _swift_os.environ.get("STRATA_MTP_EXPERTS", "native")
_swift_build = _swift_slots.get(_swift_quant, _swift_quant)
if _swift_build in GGUF_QUANTS:
    GGUF_QUANTS[_swift_build]["mtp_in_file"] = _swift_mtp_source == "embedded"

_original_swift_mtp_rt_name = gguf_mtp_rt_name
def gguf_mtp_rt_name(build=None):
    if build == _swift_build and _swift_mtp_source == "embedded":
        return "mtp-rt-blk40-" + _swift_mtp_experts
    return _original_swift_mtp_rt_name(build)
