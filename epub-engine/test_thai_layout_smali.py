#!/usr/bin/env python3
"""Regression checks for Thai line layout and synthetic mixed-script spacing."""
from pathlib import Path
import unicodedata

book = Path("smali/com/neverland/engbook/bookobj/AlBookEng.smali").read_text()
thai = Path("smali/com/neverland/engbook/util/ThaiWordBreaks.smali").read_text()
start = book.index(".method private addWordToItem0")
end = book.index(".end method", start)
method = book[start:end]
assert method.count("ThaiWordBreaks;->apply([C[B[BI)V") == 3
# Each call must pass the actual mixedGap array, not an unrelated live register.
assert method.count("iget-object v3, v10, Lcom/neverland/engbook/util/AlOneWord;->mixedGap:[B") == 2
assert method.count("invoke-static {v0, v1, v3, v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->apply([C[B[BI)V") == 2
assert method.count("iget-object v5, v10, Lcom/neverland/engbook/util/AlOneWord;->mixedGap:[B") == 1
assert method.count("invoke-static {v2, v3, v5, v4}, Lcom/neverland/engbook/util/ThaiWordBreaks;->apply([C[B[BI)V") == 1
# The marker comparison uses a low integral register accepted by const/16.
# Keep v6 separate because ART previously reported a Byte/Conflict at its merge.
assert "const/16 v5, 0x42" in method
assert "if-ne v2, v5, :cond_11" in method
assert "const/16 v23, 0x42" not in method
assert "iget-object v22, v10, Lcom/neverland/engbook/util/AlOneWord;->mixedGap:[B" not in method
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

# The feature is intentionally one-way: add a post-token gap only when a
# non-Thai letter/digit or punctuation/symbol is immediately before Thai.
mixed_start = thai.index(".method private static isMixedScriptBoundary([CI)Z")
mixed_end = thai.index(".end method", mixed_start)
mixed = thai[mixed_start:mixed_end]
assert "Character;->isLetterOrDigit(C)Z" in mixed
assert "Character;->getType(C)I" in mixed
assert "mixed_quote_context" in mixed
assert "isOpeningPunctuation(C)Z" in mixed
opening_start = thai.index(".method private static isOpeningPunctuation(C)Z")
opening_end = thai.index(".end method", opening_start)
opening = thai[opening_start:opening_end]
assert "Character;->getType(C)I" in opening
assert "const/16 v1, 0x15" in opening and "const/16 v1, 0x1d" in opening
assert "ThaiWordBreaks;->isMixedScriptBoundary([CI)Z" in thai
assert "const/16 v1, 0x44" not in thai
assert "apply([C[B[BI)V" in thai
assert ".method public static apply([C[BI)V" in thai
legacy_start = thai.index(".method public static apply([C[BI)V")
legacy_end = thai.index(".end method", legacy_start)
legacy_apply = thai[legacy_start:legacy_end]
assert "new-array v0, p2, [B" in legacy_apply
assert "invoke-static {p0, p1, v0, p2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->apply([C[B[BI)V" in legacy_apply
apply_start = thai.index(".method public static apply([C[B[BI)V")
apply_end = thai.index(".end method", apply_start)
apply_method = thai[apply_start:apply_end]
# Descriptor order is char[], hyph[], mixedGap[], length. ART must see p3
# as the integer length and p2 as the byte[] side channel throughout apply().
assert "if-lez p3, :apply_done" in apply_method
assert "aput-byte v1, p2, v0" in apply_method
assert "if-lez p2, :apply_done" not in apply_method
assert "aput-byte v1, p3, v0" not in apply_method

# Synthetic gap must be visible-width NBSP, not zero-width space or ordinary
# U+0020 (which would be counted as source whitespace by Thai Justify).
add_start = book.index(".method private static addSpace2I")
add_end = book.index(".end method", add_start)
add_space = book[add_start:add_end]
assert "->mixedGap:[B" in add_space
assert "->mixedGapWidth:I" in book
assert "space_width_current:I" in book
assert "const/16 v2, 0xa0" in add_space
assert "const/16 v2, 0x200b" not in add_space
assert ".method private static addMixedSpaceAtBoundary(" in book
assert "addMixedSpaceAtBoundary(Lcom/neverland/engbook/util/AlOneItem;" in book
assert "apply([C[B[BI)V" in book
assert "const/16 v2, 0x20" in add_space

# Also consume a mixed-gap marker when it lands at the copied chunk's end.
copy_start = book.index(".method private static addWord2I")
copy_end = book.index(".end method", copy_start)
copy_method = book[copy_start:copy_end]
assert "if-ge v2, p2, :thai_word_space_skip" in copy_method
assert "if-ge p2, v0, :cond_8" in copy_method
assert "aget-byte v0, v0, p2" in copy_method
assert "addMixedSpaceAtBoundary(Lcom/neverland/engbook/util/AlOneItem;" in copy_method

THAI = range(0x0E00, 0x0E80)
OPENING = set('([{<«“‘「『【〔〈《〖〘〚')
QUOTES = {'"', "'"}
def is_thai(ch):
    return ord(ch) in THAI

def needs_post_token_gap(text, index):
    if index <= 0 or index >= len(text) or not is_thai(text[index]):
        return False
    previous = text[index - 1]
    if is_thai(previous) or previous.isspace():
        return False
    if previous.isalnum():
        return True
    if previous in QUOTES:
        return index >= 2 and not text[index - 2].isspace() and text[index - 2] not in OPENING
    if previous in OPENING or unicodedata.category(previous) in ("Ps", "Pi"):
        return False
    return unicodedata.category(previous)[0] in ("P", "S")

def add_expected_gaps(text):
    out = []
    for i, ch in enumerate(text):
        if needs_post_token_gap(text, i):
            out.append("\u00a0")
        out.append(ch)
    return "".join(out)

cases = {
    '"ข้อความ"ไทย': '"ข้อความ"\u00a0ไทย',
    "'ข้อความ'ไทย": "'ข้อความ'\u00a0ไทย",
    "ABCไทย": "ABC\u00a0ไทย",
    "123ไทย": "123\u00a0ไทย",
    "คำไทย!ไทย": "คำไทย!\u00a0ไทย",
    "คำไทย…ไทย": "คำไทย…\u00a0ไทย",
    "คำไทย©ไทย": "คำไทย©\u00a0ไทย",
    "คำไทย ไทย": "คำไทย ไทย",
    "ABC XXX": "ABC XXX",
    '"ไทย': '"ไทย',
    "'ไทย": "'ไทย",
    "“ไทย": "“ไทย",
    "（ไทย": "（ไทย",
    "〈ไทย": "〈ไทย",
}
for source, expected in cases.items():
    actual = add_expected_gaps(source)
    assert actual == expected, (source, actual, expected)
print("THAI_MIXED_SCRIPT_POST_GAP_REGRESSION=PASS")
