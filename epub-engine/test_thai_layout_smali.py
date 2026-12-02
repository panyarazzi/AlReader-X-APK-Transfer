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
print("THAI_LAYOUT_SMALI_REGRESSION=PASS")

# Mixed-script spacing uses the engine's normal-width 0x44 marker, not
# the zero-width Thai-only 0x42 boundary marker.
assert ".method private static isMixedScriptBoundary([CI)Z" in thai
assert "ThaiWordBreaks;->isMixedScriptBoundary([CI)Z" in thai
assert "const/16 v1, 0x44" in thai
assert "mixed_check_quote_context" in thai

# The mixed-script separator is a zero-width-space code point with explicit
# layout width, so Thai Justify and whitespace counting do not treat it as U+0020.
const add_space_start = book.index(".method private static addSpace2I")
const add_space_end = book.index(".end method", add_space_start)
add_space = book[add_space_start:add_space_end]
assert "ThaiWordBreaks;->isMixedScriptBoundary([CI)Z" in add_space
assert "const/16 v2, 0x200b" in add_space
assert "const/16 v2, 0x20" in add_space
