#!/bin/sh
set -eu
case "${1:-run}" in run|serve) ;; *) exec /opt/strata/entrypoint.sh "$@" ;; esac
export STRATA_MODEL_QUANT="${STRATA_MODEL_QUANT:-GSQ-RCO-IQ3_S}"
export STRATA_PLE_QUANT="${STRATA_PLE_QUANT:-BF16}"
case "$STRATA_MODEL_QUANT" in
    Q4_K_S|Q4_K_M|Q4_K_XL) MODEL=UD-Q4_K_XL ;;
    IQ4_XS) MODEL=UD-IQ4_XS ;;
    GSQ-RCO-IQ2_S|GSQ-RCO-IQ3_XXS|GSQ-RCO-IQ3_S) MODEL="$STRATA_MODEL_QUANT" ;;
    *) echo "Unsupported Swift quant: $STRATA_MODEL_QUANT" >&2; exit 2 ;;
esac
export STRATA_MTP_SOURCE="${STRATA_MTP_SOURCE:-embedded}"
export STRATA_MTP_EXPERTS="${STRATA_MTP_EXPERTS:-native}"
case "$STRATA_MTP_SOURCE:$STRATA_MTP_EXPERTS" in
    embedded:native|embedded:q8_0|embedded:iq4_nl|embedded:q4_0) export DRAFTING=mtp; export SWIFT_MTP_MODE=on ;;
    upstream:native|upstream:q8_0) export DRAFTING=mtp; export SWIFT_MTP_MODE=on ;;
    off:native|off:q8_0|off:iq4_nl|off:q4_0) export DRAFTING=off; export SWIFT_MTP_MODE=off ;;
    *) echo "Unsupported MTP selection: $STRATA_MTP_SOURCE/$STRATA_MTP_EXPERTS (upstream uses fixed Q8_0)" >&2; exit 2 ;;
esac
echo "Swift MTP: $STRATA_MTP_SOURCE / $STRATA_MTP_EXPERTS"
export MODEL
export FAMILY=qwen4-35b-a3b
export PRESET="qwen4-3090-swift-$STRATA_MTP_SOURCE-$STRATA_MTP_EXPERTS"
export MODEL_PATH=/data/swift/checkpoint
/opt/swift-hf/bin/python /opt/strata/swift-download.py
exec /opt/strata/entrypoint.sh "$@"
