# Local ThinkingCap-only configuration, appended to qwen4_family.py in the ThinkingCap image.
# Keep the released catalog keys and their tested engine path. The local GGUF
# is accepted by the upstream own-file path; no upstream checksum is disabled.
import os as _tc_os

_tc_quant = _tc_os.environ.get("STRATA_MODEL_QUANT", "")
_tc_ple = _tc_os.environ.get("STRATA_PLE_QUANT", "")
_tc_slots = {
    "IQ3_XXS": "UD-IQ3_XXS",
    "IQ3_S": "UD-IQ3_XXS",
    "Q3_K_XL": "UD-IQ4_XS",
    "IQ4_XS": "UD-IQ4_XS",
    "IQ4_NL": "UD-Q4_K_M",
    "Q4_K_S": "UD-Q4_K_M",
    "Q4_K_M": "UD-Q4_K_M",
    "Q4_K_XL": "UD-Q4_K_XL",
    "Q5_K_S": "UD-Q5_K_XL",
    "Q5_K_M": "UD-Q5_K_XL",
    "Q5_K_XL": "UD-Q5_K_XL",
    "Q6_K": "UD-Q6_K_XL",
    "Q6_K_XL": "UD-Q6_K_XL",
    "Q8_0": "UD-Q8_K_XL",
    "RCO-IQ2_S": "GSQ-RCO-IQ2_S",
    "GSQ-RCO-IQ2_S": "GSQ-RCO-IQ2_S",
    "RCO-Q2_K_XL": "GSQ-RCO-Q2_K_XL",
    "GSQ-RCO-Q2_K_XL": "GSQ-RCO-Q2_K_XL",
    "RCO-IQ3_XXS": "GSQ-RCO-IQ3_XXS",
    "GSQ-RCO-IQ3_XXS": "GSQ-RCO-IQ3_XXS",
    "RCO-IQ3_S": "GSQ-RCO-IQ3_S",
    "GSQ-RCO-IQ3_S": "GSQ-RCO-IQ3_S",
    "RCO-Q3_K_XXS": "GSQ-RCO-Q3_K_XXS",
    "GSQ-RCO-Q3_K_XXS": "GSQ-RCO-Q3_K_XXS",
    "RCO-Q3_K": "GSQ-RCO-Q3_K",
    "GSQ-RCO-Q3_K": "GSQ-RCO-Q3_K",
    "RCO-Q3_K_XL": "GSQ-RCO-Q3_K_XL",
    "GSQ-RCO-Q3_K_XL": "GSQ-RCO-Q3_K_XL",
    "RCO-Q4_K_S": "GSQ-RCO-Q4_K_S",
    "GSQ-RCO-Q4_K_S": "GSQ-RCO-Q4_K_S",
}

_tc_mtp_source = _tc_os.environ.get("STRATA_MTP_SOURCE", "embedded")
_tc_mtp_experts = _tc_os.environ.get("STRATA_MTP_EXPERTS", "native")
_tc_build = _tc_slots.get(_tc_quant, _tc_quant)

if _tc_build in GGUF_QUANTS:
    if _tc_ple in GGUF_PLE_SHARDS:
        GGUF_QUANTS[_tc_build]["ple"] = _tc_ple
    elif _tc_ple == "BF16":
        GGUF_QUANTS[_tc_build]["ple_extra"] = tuple(
            dict.fromkeys((*GGUF_QUANTS[_tc_build].get("ple_extra", ()), "BF16"))
        )
        GGUF_QUANTS[_tc_build]["ple_options"] = tuple(
            dict.fromkeys((*GGUF_QUANTS[_tc_build].get("ple_options", ()), "BF16"))
        )
    # Embedded mode uses the existing upstream blk.40 preparation path even for UD.
    # Keep the selected expert format in the runtime name to isolate drafter caches.
    GGUF_QUANTS[_tc_build]["mtp_in_file"] = _tc_mtp_source == "embedded"

_original_tc_mtp_rt_name = gguf_mtp_rt_name


def gguf_mtp_rt_name(build=None):
    if build == _tc_build and _tc_mtp_source == "embedded":
        return "mtp-rt-blk40-" + _tc_mtp_experts
    return _original_tc_mtp_rt_name(build)
