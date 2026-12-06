import QtQuick
import qs.core

// Text in one style of the design's type scale (Tokens.type.*).
Text {
    property Tokens.TypeStyle textStyle: Tokens.type.body
    // Fixed-width digits, for clocks and percentages (font-variant-numeric).
    property bool tabularNumbers: false

    color: Theme.m3onSurface
    font.family: Tokens.fontFamily
    font.pixelSize: textStyle.size
    font.weight: textStyle.weight
    font.letterSpacing: textStyle.letterSpacing
    font.capitalization: textStyle.caps ? Font.AllUppercase : Font.MixedCase
    font.features: tabularNumbers ? {
        "tnum": 1
    } : {}
}
