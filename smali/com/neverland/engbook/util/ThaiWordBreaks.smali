.class public final Lcom/neverland/engbook/util/ThaiWordBreaks;
.super Ljava/lang/Object;
.source "SourceFile"

# Add dictionary word boundaries as native CJK-style break markers.
# 0x42 is consumed by the existing AlBookEng line-break path.
.method public static apply([C[BI)V
    .locals 8

    if-lez p2, :apply_done

    # First disable the legacy per-character Thai break opportunities.
    # Only dictionary-approved boundaries are re-enabled below.
    const/4 v0, 0x1

    :apply_lock_scan
    if-ge v0, p2, :apply_lock_done
    add-int/lit8 v1, v0, -0x1
    aget-char v2, p0, v1
    aget-char v3, p0, v0
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v4
    if-eqz v4, :apply_lock_next
    invoke-static {v3}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v4
    if-eqz v4, :apply_lock_next
    const/16 v4, 0x38
    aput-byte v4, p1, v0

    :apply_lock_next
    add-int/lit8 v0, v0, 0x1
    goto :apply_lock_scan

    :apply_lock_done
    const/4 v0, 0x0

    :apply_scan
    if-ge v0, p2, :apply_done
    aget-char v1, p0, v0
    invoke-static {v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v1
    if-nez v1, :apply_found
    add-int/lit8 v0, v0, 0x1
    goto :apply_scan

    :apply_found
    new-instance v0, Ljava/util/Locale;
    const-string v1, "th"
    invoke-direct {v0, v1}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V
    invoke-static {v0}, Ljava/text/BreakIterator;->getWordInstance(Ljava/util/Locale;)Ljava/text/BreakIterator;
    move-result-object v0

    new-instance v1, Ljava/lang/String;
    const/4 v2, 0x0
    invoke-direct {v1, p0, v2, p2}, Ljava/lang/String;-><init>([CII)V
    invoke-virtual {v0, v1}, Ljava/text/BreakIterator;->setText(Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/text/BreakIterator;->first()I
    move-result v1

    :apply_next
    invoke-virtual {v0}, Ljava/text/BreakIterator;->next()I
    move-result v1
    const/4 v2, -0x1
    if-eq v1, v2, :apply_done
    if-lez v1, :apply_next
    if-lt v1, p2, :apply_candidate
    goto :apply_next

    :apply_candidate
    invoke-static {p0, v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiBoundary([CI)Z
    move-result v2
    if-eqz v2, :apply_next
    const/16 v3, 0x42
    aput-byte v3, p1, v1
    goto :apply_next

    :apply_done
    return-void
.end method

.method public static isSafeBreak([CI)Z
    .locals 5

    if-lez p1, :safe_break_no
    array-length v0, p0
    if-lt p1, v0, :safe_break_check
    goto :safe_break_no

    :safe_break_check
    add-int/lit8 v0, p1, -0x1
    aget-char v1, p0, v0
    aget-char v2, p0, p1

    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiMark(C)Z
    move-result v3
    if-nez v3, :safe_break_no
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiDependentVowel(C)Z
    move-result v3
    if-nez v3, :safe_break_no

    const/16 v3, 0xe2f
    if-ne v2, v3, :safe_break_check_mai_yamok
    goto :safe_break_no
    :safe_break_check_mai_yamok
    const/16 v3, 0xe46
    if-ne v2, v3, :safe_break_check_leading_vowel
    goto :safe_break_no

    :safe_break_check_leading_vowel
    const/16 v3, 0xe40
    if-lt v1, v3, :safe_break_check_punctuation
    const/16 v3, 0xe44
    if-gt v1, v3, :safe_break_check_punctuation
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiConsonant(C)Z
    move-result v3
    if-nez v3, :safe_break_no

    :safe_break_check_punctuation
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isClosingPunctuation(C)Z
    move-result v3
    if-nez v3, :safe_break_no
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isOpeningPunctuation(C)Z
    move-result v3
    if-nez v3, :safe_break_no
    invoke-static {v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isOpeningPunctuation(C)Z
    move-result v3
    if-nez v3, :safe_break_no

    invoke-static {v1}, Ljava/lang/Character;->isHighSurrogate(C)Z
    move-result v3
    if-eqz v3, :safe_break_check_digits
    invoke-static {v2}, Ljava/lang/Character;->isLowSurrogate(C)Z
    move-result v3
    if-eqz v3, :safe_break_check_digits
    goto :safe_break_no

    :safe_break_check_digits
    invoke-static {v1}, Ljava/lang/Character;->isDigit(C)Z
    move-result v3
    if-eqz v3, :safe_break_yes
    invoke-static {v2}, Ljava/lang/Character;->isDigit(C)Z
    move-result v3
    if-eqz v3, :safe_break_yes
    goto :safe_break_no

    :safe_break_yes
    const/4 v0, 0x1
    return v0

    :safe_break_no
    const/4 v0, 0x0
    return v0
.end method

.method public static isThaiBoundary([CI)Z
    .locals 6

    if-lez p1, :thai_boundary_no
    array-length v0, p0
    if-lt p1, v0, :thai_boundary_check
    goto :thai_boundary_no

    :thai_boundary_check
    add-int/lit8 v0, p1, -0x1
    aget-char v1, p0, v0
    aget-char v2, p0, p1

    invoke-static {v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v3
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v4
    and-int/2addr v3, v4
    if-eqz v3, :thai_boundary_no

    const/16 v3, 0x200b
    if-ne v1, v3, :thai_check_next_zwsp
    goto :thai_boundary_no

    :thai_check_next_zwsp
    if-ne v2, v3, :thai_check_mark
    goto :thai_boundary_no

    :thai_check_mark
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiMark(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiDependentVowel(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no
    invoke-static {v1}, Ljava/lang/Character;->isDigit(C)Z
    move-result v3
    if-eqz v3, :thai_check_sara_am
    invoke-static {v2}, Ljava/lang/Character;->isDigit(C)Z
    move-result v3
    if-eqz v3, :thai_check_sara_am
    goto :thai_boundary_no

    :thai_check_sara_am
    const/16 v3, 0xe33
    if-ne v2, v3, :thai_check_mai_yamok
    goto :thai_boundary_no

    :thai_check_mai_yamok
    const/16 v3, 0xe46
    if-ne v2, v3, :thai_check_paiyannoi
    goto :thai_boundary_no

    :thai_check_paiyannoi
    const/16 v3, 0xe2f
    if-ne v2, v3, :thai_check_decomposed_sara_am
    goto :thai_boundary_no

    :thai_check_decomposed_sara_am
    const/16 v3, 0xe4d
    if-ne v1, v3, :thai_check_leading_vowel
    const/16 v3, 0xe32
    if-ne v2, v3, :thai_check_leading_vowel
    goto :thai_boundary_no

    :thai_check_leading_vowel
    const/16 v3, 0xe40
    if-lt v1, v3, :thai_check_punctuation
    const/16 v3, 0xe44
    if-gt v1, v3, :thai_check_punctuation
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiConsonant(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no

    :thai_check_punctuation
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isClosingPunctuation(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isOpeningPunctuation(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no
    invoke-static {v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isOpeningPunctuation(C)Z
    move-result v3
    if-nez v3, :thai_boundary_no

    const/4 v0, 0x1
    return v0

    :thai_boundary_no
    const/4 v0, 0x0
    return v0
.end method


.method public static isThaiGraphemeBoundary([CI)Z
    .locals 4
    if-lez p1, :thai_grapheme_no
    array-length v0, p0
    if-lt p1, v0, :thai_grapheme_check
    goto :thai_grapheme_no
    :thai_grapheme_check
    add-int/lit8 v0, p1, -0x1
    aget-char v1, p0, v0
    aget-char v2, p0, p1
    invoke-static {v1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v3
    if-eqz v3, :thai_grapheme_no
    invoke-static {v2}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThai(C)Z
    move-result v3
    if-eqz v3, :thai_grapheme_no
    invoke-static {p0, p1}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isSafeBreak([CI)Z
    move-result v0
    return v0
    :thai_grapheme_no
    const/4 v0, 0x0
    return v0
.end method

# Thai-only Page Justify; existing Latin/CJK and explicit-space behavior is unchanged.
# Cap extra width per boundary at twice the normal space width.
.method public static applyThaiJustify(Lcom/neverland/engbook/util/AlOneItem;Lcom/neverland/engbook/util/AlPreferenceOptions;Lcom/neverland/engbook/util/AlPaintFont;)V
    .locals 20
    iget-boolean v0, p1, Lcom/neverland/engbook/util/AlPreferenceOptions;->justify:Z
    if-eqz v0, :thai_justify_done
    iget-boolean v0, p0, Lcom/neverland/engbook/util/AlOneItem;->isEnd:Z
    if-nez v0, :thai_justify_done
    iget-object v0, p0, Lcom/neverland/engbook/util/AlOneItem;->text:[C
    iget v1, p0, Lcom/neverland/engbook/util/AlOneItem;->count:I
    const/4 v2, 0x0
    const/4 v3, 0x0
    :thai_justify_scan
    if-ge v2, v1, :thai_justify_scan_done
    aget-char v4, v0, v2
    const/16 v5, 0x20
    if-eq v4, v5, :thai_justify_done
    invoke-static {v4}, Lcom/neverland/engbook/unicode/AlUnicode;->isChineze(C)Z
    move-result v5
    if-eqz v5, :thai_justify_scan_boundary
    goto :thai_justify_done
    :thai_justify_scan_boundary
    add-int/lit8 v5, v2, 0x1
    if-ge v5, v1, :thai_justify_scan_next
    invoke-static {v0, v5}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiGraphemeBoundary([CI)Z
    move-result v6
    if-eqz v6, :thai_justify_scan_next
    add-int/lit8 v3, v3, 0x1
    :thai_justify_scan_next
    add-int/lit8 v2, v2, 0x1
    goto :thai_justify_scan
    :thai_justify_scan_done
    if-lez v3, :thai_justify_done
    iget v7, p0, Lcom/neverland/engbook/util/AlOneItem;->allWidth:I
    iget v8, p0, Lcom/neverland/engbook/util/AlOneItem;->textWidth:I
    sub-int/2addr v7, v8
    if-lez v7, :thai_justify_done
    iget v8, p2, Lcom/neverland/engbook/util/AlPaintFont;->space_width_current:I
    if-lez v8, :thai_justify_done
    mul-int/lit8 v8, v8, 0x2
    mul-int v9, v8, v3
    if-le v7, v9, :thai_justify_cap_done
    move v7, v9
    :thai_justify_cap_done
    div-int v8, v7, v3
    rem-int v9, v7, v3
    iget-object v10, p0, Lcom/neverland/engbook/util/AlOneItem;->width:[I
    iget-object v11, p0, Lcom/neverland/engbook/util/AlOneItem;->style:[J
    const-wide v12, 0x4000000000000000L
    const/4 v2, 0x0
    :thai_justify_apply
    add-int/lit8 v5, v2, 0x1
    if-ge v5, v1, :thai_justify_done
    invoke-static {v0, v5}, Lcom/neverland/engbook/util/ThaiWordBreaks;->isThaiGraphemeBoundary([CI)Z
    move-result v6
    if-eqz v6, :thai_justify_apply_next
    move v6, v8
    if-lez v9, :thai_justify_add_width
    add-int/lit8 v6, v6, 0x1
    add-int/lit8 v9, v9, -0x1
    :thai_justify_add_width
    aget v18, v10, v2
    add-int v18, v18, v6
    aput v18, v10, v2
    aget-wide v14, v11, v2
    and-long v14, v14, v12
    const-wide/16 v16, 0x0
    cmp-long v18, v14, v16
    if-nez v18, :thai_justify_clear_kerning
    add-int/lit8 v19, v2, 0x1
    aget-wide v14, v11, v19
    or-long/2addr v14, v12
    aput-wide v14, v11, v19
    goto :thai_justify_apply_next
    :thai_justify_clear_kerning
    add-int/lit8 v19, v2, 0x1
    aget-wide v14, v11, v19
    const-wide v16, -0x4000000000000001L
    and-long/2addr v14, v16
    aput-wide v14, v11, v19
    :thai_justify_apply_next
    add-int/lit8 v2, v2, 0x1
    goto :thai_justify_apply
    :thai_justify_done
    return-void
.end method

.method private static isThai(C)Z
    .locals 1
    const/16 v0, 0xe00
    if-lt p0, v0, :thai_no
    const/16 v0, 0xe7f
    if-gt p0, v0, :thai_no
    const/4 v0, 0x1
    return v0
    :thai_no
    const/4 v0, 0x0
    return v0
.end method

.method private static isThaiConsonant(C)Z
    .locals 1
    const/16 v0, 0xe01
    if-lt p0, v0, :thai_consonant_no
    const/16 v0, 0xe2e
    if-gt p0, v0, :thai_consonant_no
    const/4 v0, 0x1
    return v0
    :thai_consonant_no
    const/4 v0, 0x0
    return v0
.end method

.method private static isThaiDependentVowel(C)Z
    .locals 1
    const/16 v0, 0xe30
    if-eq p0, v0, :thai_dependent_yes
    const/16 v0, 0xe32
    if-eq p0, v0, :thai_dependent_yes
    const/16 v0, 0xe33
    if-eq p0, v0, :thai_dependent_yes
    const/16 v0, 0xe45
    if-eq p0, v0, :thai_dependent_yes
    const/4 v0, 0x0
    return v0
    :thai_dependent_yes
    const/4 v0, 0x1
    return v0
.end method

.method private static isThaiMark(C)Z
    .locals 1
    const/16 v0, 0xe31
    if-ne p0, v0, :thai_mark_check_34
    const/4 v0, 0x1
    return v0

    :thai_mark_check_34
    const/16 v0, 0xe34
    if-lt p0, v0, :thai_mark_check_47
    const/16 v0, 0xe3a
    if-gt p0, v0, :thai_mark_check_47
    const/4 v0, 0x1
    return v0

    :thai_mark_check_47
    const/16 v0, 0xe47
    if-lt p0, v0, :thai_mark_no
    const/16 v0, 0xe4e
    if-gt p0, v0, :thai_mark_no
    const/4 v0, 0x1
    return v0

    :thai_mark_no
    const/4 v0, 0x0
    return v0
.end method

.method private static isClosingPunctuation(C)Z
    .locals 1
    const/16 v0, 0x21
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x22
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x27
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x29
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x2c
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x2e
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3a
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3b
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3f
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x5d
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x7d
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x2019
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x201d
    if-eq p0, v0, :closing_yes
    const/16 v0, 0xbb
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3009
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x300b
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x300d
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x300f
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3011
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3015
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3017
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x3019
    if-eq p0, v0, :closing_yes
    const/16 v0, 0x301b
    if-eq p0, v0, :closing_yes
    const/4 v0, 0x0
    return v0
    :closing_yes
    const/4 v0, 0x1
    return v0
.end method

.method private static isOpeningPunctuation(C)Z
    .locals 1
    const/16 v0, 0x22
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x27
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x28
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x5b
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x7b
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x2018
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x201c
    if-eq p0, v0, :opening_yes
    const/16 v0, 0xab
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x3008
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x300a
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x300c
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x300e
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x3010
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x3014
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x3016
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x3018
    if-eq p0, v0, :opening_yes
    const/16 v0, 0x301a
    if-eq p0, v0, :opening_yes
    const/4 v0, 0x0
    return v0
    :opening_yes
    const/4 v0, 0x1
    return v0
.end method