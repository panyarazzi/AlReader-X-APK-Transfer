.class public final Lcom/neverland/engbook/unicode/AlThaiJustify;
.super Ljava/lang/Object;
.source "SourceFile"


.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


.method private static isThaiPreviousChar(C)Z
    .locals 2

    const/16 v0, 0xe00

    if-lt p0, v0, :false

    const/16 v0, 0xe7f

    if-gt p0, v0, :false

    const/16 v0, 0xe40

    if-lt p0, v0, :type_check

    const/16 v0, 0xe44

    if-le p0, v0, :false

    :type_check
    invoke-static {p0}, Ljava/lang/Character;->getType(C)I

    move-result v0

    const/4 v1, 0x1

    if-lt v0, v1, :false

    const/16 v1, 0x8

    if-le v0, v1, :true

    :false
    const/4 p0, 0x0

    return p0

    :true
    const/4 p0, 0x1

    return p0
.end method


.method private static isThaiWordStart(C)Z
    .locals 1

    const/16 v0, 0xe01

    if-lt p0, v0, :leading_vowel

    const/16 v0, 0xe2e

    if-le p0, v0, :true

    :leading_vowel
    const/16 v0, 0xe40

    if-lt p0, v0, :false

    const/16 v0, 0xe44

    if-le p0, v0, :true

    :false
    const/4 p0, 0x0

    return p0

    :true
    const/4 p0, 0x1

    return p0
.end method


.method public static getThaiWordBoundaryFlags([CI)[Z
    .locals 6

    if-eqz p0, :return_null

    if-lez p1, :return_null

    array-length v0, p0

    if-gt p1, v0, :return_null

    const/4 v0, 0x0

    :scan
    if-ge v0, p1, :return_null

    aget-char v1, p0, v0

    const/16 v2, 0xe00

    if-lt v1, v2, :scan_next

    const/16 v2, 0xe7f

    if-le v1, v2, :found

    :scan_next
    add-int/lit8 v0, v0, 0x1

    goto :scan

    :return_null
    const/4 v0, 0x0

    return-object v0

    :found
    new-array v0, p1, [Z

    new-instance v1, Ljava/lang/String;

    const/4 v2, 0x0

    invoke-direct {v1, p0, v2, p1}, Ljava/lang/String;-><init>([CII)V

    new-instance v2, Ljava/util/Locale;

    const-string v3, "th"

    invoke-direct {v2, v3}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V

    invoke-static {v2}, Ljava/text/BreakIterator;->getWordInstance(Ljava/util/Locale;)Ljava/text/BreakIterator;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/text/BreakIterator;->setText(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/text/BreakIterator;->first()I

    :boundary_loop
    invoke-virtual {v2}, Ljava/text/BreakIterator;->next()I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :done

    if-lez v3, :boundary_loop

    if-ge v3, p1, :boundary_loop

    add-int/lit8 v4, v3, -0x1

    aget-char v4, p0, v4

    invoke-static {v4}, Lcom/neverland/engbook/unicode/AlThaiJustify;->isThaiPreviousChar(C)Z

    move-result v4

    if-eqz v4, :boundary_loop

    aget-char v4, p0, v3

    invoke-static {v4}, Lcom/neverland/engbook/unicode/AlThaiJustify;->isThaiWordStart(C)Z

    move-result v4

    if-eqz v4, :boundary_loop

    const/4 v4, 0x1

    aput-boolean v4, v0, v3

    goto :boundary_loop

    :done
    return-object v0
.end method
