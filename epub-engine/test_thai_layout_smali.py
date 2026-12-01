#!/usr/bin/env python3
"""Static regression checks for Thai line breaking and Page Justify Smali wiring."""
from pathlib import Path
book = Path("smali/com/neverland/engbook/bookobj/AlBookEng.smali").read_text()
thai = Path("smali/com/neverland/engbook/util/ThaiWordBreaks.smali").read_text()
start = book.index(".method private addWordToItem0")
end = book.index(".end method", start)
method = book[start:end]
assert method.count("ThaiWordBreaks;->apply([C[BI)V") == 3
assert "ThaiWordBreaks;->isSafeBreak([CI)Z" in method
start = book.index(".method private prepareColumn")
end = book.index(".end method", start)
prepare = book[start:end]
assert "ThaiWordBreaks;->applyThaiJustify(Lcom/neverland/engbook/util/AlOneItem;Lcom/neverland/engbook/util/AlPreferenceOptions;Lcom/neverland/engbook/util/AlPaintFont;)V" in prepare
assert prepare.index("\n    :cond_32\n") < prepare.index("ThaiWordBreaks;->applyThaiJustify") < prepare.index("\n    :goto_1d\n")
assert ".method public static isThaiGraphemeBoundary([CI)Z" in thai
assert ".method public static applyThaiJustify(" in thai
assert "ThaiWordBreaks;->isSafeBreak([CI)Z" in thai
assert "->width:[I" in thai and "->style:[J" in thai
assert "->space_width_current:I" in thai

# Explicit CSS text-align:justify (0x4000000000000) must reach the shared
# Justify path when the reader-level preference is enabled. The CJK-special
# preference must not short-circuit this path.
justify_pref = prepare.index("iget-boolean v14, v14, Lcom/neverland/engbook/util/AlPreferenceOptions;->justify:Z")
justify_gate_start = prepare.rfind("iget-boolean v15, v14, Lcom/neverland/engbook/util/AlPreferenceOptions;->useChinezeSpecial:Z", 0, justify_pref)
assert justify_gate_start >= 0
assert "if-eqz v15, :cond_25" not in prepare[justify_gate_start:justify_pref]
assert "if-eqz v14, :cond_25" in prepare[justify_pref:justify_pref + 160]
print("THAI_LAYOUT_SMALI_REGRESSION=PASS")
