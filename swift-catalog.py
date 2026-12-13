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
