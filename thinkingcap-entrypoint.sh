#!/bin/sh
set -eu
case "${1:-run}" in run|serve) ;; *) exec /opt/strata/entrypoint.sh "$@" ;; esac
export STRATA_MODEL_QUANT="${STRATA_MODEL_QUANT:-RCO-Q4_K_S}"
export STRATA_PLE_QUANT="${STRATA_PLE_QUANT:-BF16}"
case "$STRATA_MODEL_QUANT" in
    IQ3_XXS|IQ3_S) MODEL=UD-IQ3_XXS ;;
    Q3_K_XL|IQ4_XS) MODEL=UD-IQ4_XS ;;
    IQ4_NL|Q4_K_S|Q4_K_M) MODEL=UD-Q4_K_M ;;
    Q4_K_XL) MODEL=UD-Q4_K_XL ;;
    Q5_K_S|Q5_K_M|Q5_K_XL) MODEL=UD-Q5_K_XL ;;
    Q6_K|Q6_K_XL) MODEL=UD-Q6_K_XL ;;
    Q8_0) MODEL=UD-Q8_K_XL ;;
    RCO-IQ2_S|GSQ-RCO-IQ2_S) MODEL=GSQ-RCO-IQ2_S ;;
    RCO-Q2_K_XL|GSQ-RCO-Q2_K_XL) MODEL=GSQ-RCO-Q2_K_XL ;;
    RCO-IQ3_XXS|GSQ-RCO-IQ3_XXS) MODEL=GSQ-RCO-IQ3_XXS ;;
    RCO-IQ3_S|GSQ-RCO-IQ3_S) MODEL=GSQ-RCO-IQ3_S ;;
    RCO-Q3_K_XXS|GSQ-RCO-Q3_K_XXS) MODEL=GSQ-RCO-Q3_K_XXS ;;
    RCO-Q3_K|GSQ-RCO-Q3_K) MODEL=GSQ-RCO-Q3_K ;;
    RCO-Q3_K_XL|GSQ-RCO-Q3_K_XL) MODEL=GSQ-RCO-Q3_K_XL ;;
    RCO-Q4_K_S|GSQ-RCO-Q4_K_S) MODEL=GSQ-RCO-Q4_K_S ;;
    *) echo "Unsupported ThinkingCap quant: $STRATA_MODEL_QUANT" >&2; exit 2 ;;
esac
export STRATA_MTP_SOURCE="${STRATA_MTP_SOURCE:-embedded}"
export STRATA_MTP_EXPERTS="${STRATA_MTP_EXPERTS:-native}"
case "${STRATA_DRAFTING:-}" in
    dflash2)
        export DRAFTING=dflash2
        export PRESET="qwen4-3090-thinkingcap-dflash2"
        echo "ThinkingCap drafting: dflash2"
        ;;
    ""|mtp)
        case "$STRATA_MTP_SOURCE:$STRATA_MTP_EXPERTS" in
            embedded:native|embedded:q8_0|embedded:iq4_nl|embedded:q4_0) export DRAFTING=mtp ;;
            upstream:native|upstream:q8_0) export DRAFTING=mtp ;;
            off:native|off:q8_0|off:iq4_nl|off:q4_0) export DRAFTING=off ;;
            *) echo "Unsupported MTP selection: $STRATA_MTP_SOURCE/$STRATA_MTP_EXPERTS (upstream uses fixed Q8_0)" >&2; exit 2 ;;
        esac
        export PRESET="qwen4-3090-thinkingcap-$STRATA_MTP_SOURCE-$STRATA_MTP_EXPERTS"
        echo "ThinkingCap MTP: $STRATA_MTP_SOURCE / $STRATA_MTP_EXPERTS"
        ;;
    auto|off)
        export DRAFTING="$STRATA_DRAFTING"
        export PRESET="qwen4-3090-thinkingcap-$STRATA_DRAFTING"
        echo "ThinkingCap drafting: $STRATA_DRAFTING"
        ;;
    *) echo "Unsupported STRATA_DRAFTING: $STRATA_DRAFTING (use mtp, dflash2, auto, or off)" >&2; exit 2 ;;
esac
export MODEL
export FAMILY=qwen4-35b-a3b
export MODEL_PATH=/data/thinkingcap/checkpoint
/opt/thinkingcap-hf/bin/python /opt/strata/thinkingcap-download.py
exec /opt/strata/entrypoint.sh "$@"
