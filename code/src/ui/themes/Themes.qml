import QtQuick
pragma Singleton

QtObject {
    // TODO: need a function to get system preferences for theme

    // margins
    readonly property int m_0: 0
    readonly property int m_1: 4
    readonly property int m_2: 8
    readonly property int m_3: 12
    readonly property int m_4: 16
    readonly property int m_5: 20
    readonly property int m_6: 24
    readonly property int m_8: 32
    readonly property int m_10: 40
    readonly property int m_12: 48
    readonly property int m_16: 64
    readonly property int m_20: 80
    readonly property int m_24: 96
    readonly property int m_32: 128
    readonly property int m_40: 160
    readonly property int m_48: 192
    readonly property int m_56: 224
    readonly property int m_64: 256
    // padding
    readonly property int p_0: 0
    readonly property int p_1: 4
    readonly property int p_2: 8
    readonly property int p_3: 12
    readonly property int p_4: 16
    readonly property int p_5: 20
    readonly property int p_6: 24
    readonly property int p_8: 32
    readonly property int p_10: 40
    readonly property int p_12: 48
    readonly property int p_16: 64
    readonly property int p_20: 80
    readonly property int p_24: 96
    readonly property int p_32: 128
    readonly property int p_40: 160
    readonly property int p_48: 192
    readonly property int p_56: 224
    readonly property int p_64: 256
    // height
    readonly property int h_0: 0
    readonly property int h_1: 4
    readonly property int h_2: 8
    readonly property int h_3: 12
    readonly property int h_4: 16
    readonly property int h_5: 20
    readonly property int h_6: 24
    readonly property int h_8: 32
    readonly property int h_10: 40
    readonly property int h_12: 48
    readonly property int h_16: 64
    readonly property int h_20: 80
    readonly property int h_24: 96
    readonly property int h_32: 128
    readonly property int h_40: 160
    readonly property int h_48: 192
    readonly property int h_56: 224
    readonly property int h_64: 256
    // width
    readonly property int w_0: 0
    readonly property int w_1: 4
    readonly property int w_2: 8
    readonly property int w_3: 12
    readonly property int w_4: 16
    readonly property int w_5: 20
    readonly property int w_6: 24
    readonly property int w_8: 32
    readonly property int w_10: 40
    readonly property int w_12: 48
    readonly property int w_16: 64
    readonly property int w_20: 80
    readonly property int w_24: 96
    readonly property int w_32: 128
    readonly property int w_40: 160
    readonly property int w_48: 192
    readonly property int w_56: 224
    readonly property int w_64: 256
    // border radius
    readonly property int rounded_xs: 2
    readonly property int rounded_sm: 4
    readonly property int rounded_md: 6
    readonly property int rounded_lg: 8
    readonly property int rounded_xl: 12
    readonly property int rounded_2xl: 16
    readonly property int rounded_3xl: 24
    readonly property int rounded_full: 9999
    // FONTS
    property FontLoader jetbrainsMono
    readonly property string defaultFont: jetbrainsMono.name
    readonly property int text_xs: 6
    readonly property int text_sm: 8
    readonly property int text_base: 10
    readonly property int text_lg: 12
    readonly property int text_xl: 14
    readonly property int text_2xl: 18
    readonly property int text_3xl: 24
    readonly property int text_4xl: 30
    readonly property int text_5xl: 42
    readonly property int text_6xl: 54
    readonly property int text_7xl: 66
    readonly property int text_8xl: 90
    readonly property int text_9xl: 122
    // font weights
    readonly property int font_thin: 300
    readonly property int font_extralight: 300
    readonly property int font_light: 300
    readonly property int font_normal: 400
    readonly property int font_medium: 500
    readonly property int font_semibold: 600
    readonly property int font_bold: 700
    readonly property int font_extrabold: 800
    readonly property int font_black: 900
    // durations
    readonly property int duration_75: 75
    readonly property int duration_100: 100
    readonly property int duration_150: 150
    readonly property int duration_200: 200
    readonly property int duration_300: 300
    // theme data
    readonly property var themeData: {
        "Latte": {
            "rosewater": "#dc8a78",
            "flamingo": "#dd7878",
            "pink": "#ea76cb",
            "mauve": "#8839ef",
            "red": "#d20f39",
            "maroon": "#e64553",
            "peach": "#fe640b",
            "yellow": "#df8e1d",
            "green": "#40a02b",
            "teal": "#179299",
            "sky": "#04a5e5",
            "sapphire": "#209fb5",
            "blue": "#1e66f5",
            "lavender": "#7287fd",
            "text": "#4c4f69",
            "subtext1": "#5c5f77",
            "subtext0": "#6c6f85",
            "overlay2": "#7c7f93",
            "overlay1": "#8c8fa1",
            "overlay0": "#9ca0b0",
            "surface2": "#acb0be",
            "surface1": "#bcc0cc",
            "surface0": "#ccd0da",
            "base": "#eff1f5",
            "mantle": "#e6e9ef",
            "crust": "#dce0e8"
        },
        "Frappe": {
            "rosewater": "#f2d5cf",
            "flamingo": "#eebebe",
            "pink": "#f4b8e4",
            "mauve": "#ca9ee6",
            "red": "#e78284",
            "maroon": "#ea999c",
            "peach": "#ef9f76",
            "yellow": "#e5c890",
            "green": "#a6d189",
            "teal": "#81c8be",
            "sky": "#99d1db",
            "sapphire": "#85c1dc",
            "blue": "#8caaee",
            "lavender": "#babbf1",
            "text": "#c6d0f5",
            "subtext1": "#b5bfe2",
            "subtext0": "#a5adce",
            "overlay2": "#949cbb",
            "overlay1": "#838ba7",
            "overlay0": "#737994",
            "surface2": "#626880",
            "surface1": "#51576d",
            "surface0": "#414559",
            "base": "#303446",
            "mantle": "#292c3c",
            "crust": "#232634"
        },
        "Macchiato": {
            "rosewater": "#f4dbd6",
            "flamingo": "#f0c6c6",
            "pink": "#f5bde6",
            "mauve": "#c6a0f6",
            "red": "#ed8796",
            "maroon": "#ee99a0",
            "peach": "#f5a97f",
            "yellow": "#eed49f",
            "green": "#a6da95",
            "teal": "#8bd5ca",
            "sky": "#91d7e3",
            "sapphire": "#7dc4e4",
            "blue": "#8aadf4",
            "lavender": "#b7bdf8",
            "text": "#cad3f5",
            "subtext1": "#b8c0e0",
            "subtext0": "#a5adcb",
            "overlay2": "#939ab7",
            "overlay1": "#8087a2",
            "overlay0": "#6e738d",
            "surface2": "#5b6078",
            "surface1": "#494d64",
            "surface0": "#363a4f",
            "base": "#24273a",
            "mantle": "#1e2030",
            "crust": "#181926"
        },
        "Mocha": {
            "rosewater": "#f5e0dc",
            "flamingo": "#f2cdcd",
            "pink": "#f5c2e7",
            "mauve": "#cba6f7",
            "red": "#f38ba8",
            "maroon": "#eba0ac",
            "peach": "#fab387",
            "yellow": "#f9e2af",
            "green": "#a6e3a1",
            "teal": "#94e2d5",
            "sky": "#89dceb",
            "sapphire": "#74c7ec",
            "blue": "#89b4fa",
            "lavender": "#b4befe",
            "text": "#cdd6f4",
            "subtext1": "#bac2de",
            "subtext0": "#a6adc8",
            "overlay2": "#9399b2",
            "overlay1": "#7f849c",
            "overlay0": "#6c7086",
            "surface2": "#585b70",
            "surface1": "#45475a",
            "surface0": "#313244",
            "base": "#1e1e2e",
            "mantle": "#181825",
            "crust": "#11111b"
        }
    }
    // Palette
    readonly property color rosewater: themeData[currentTheme].rosewater
    readonly property color flamingo: themeData[currentTheme].flamingo
    readonly property color pink: themeData[currentTheme].pink
    readonly property color mauve: themeData[currentTheme].mauve
    readonly property color red: themeData[currentTheme].red
    readonly property color maroon: themeData[currentTheme].maroon
    readonly property color peach: themeData[currentTheme].peach
    readonly property color yellow: themeData[currentTheme].yellow
    readonly property color green: themeData[currentTheme].green
    readonly property color teal: themeData[currentTheme].teal
    readonly property color sky: themeData[currentTheme].sky
    readonly property color sapphire: themeData[currentTheme].sapphire
    readonly property color blue: themeData[currentTheme].blue
    readonly property color lavender: themeData[currentTheme].lavender
    // text
    readonly property color text: themeData[currentTheme].text
    readonly property color subtext1: themeData[currentTheme].subtext1
    readonly property color subtext0: themeData[currentTheme].subtext0
    // overlays
    readonly property color overlay2: themeData[currentTheme].overlay2
    readonly property color overlay1: themeData[currentTheme].overlay1
    readonly property color overlay0: themeData[currentTheme].overlay0
    // surfaces
    readonly property color surface2: themeData[currentTheme].surface2
    readonly property color surface1: themeData[currentTheme].surface1
    readonly property color surface0: themeData[currentTheme].surface0
    // base
    readonly property color base: themeData[currentTheme].base
    readonly property color mantle: themeData[currentTheme].mantle
    readonly property color crust: themeData[currentTheme].crust
    // Current Theme
    property string currentTheme: "Latte"

    function getColourPalette() {
        return [rosewater, flamingo, pink, mauve, red, maroon, peach, yellow, green, teal, sky, sapphire, blue, lavender];
    }

    function getRandomColourFromPalette() {
        return getColourPalette()[Math.floor(Math.random() * getColourPalette().length)];
    }

    jetbrainsMono: FontLoader {
        source: "qrc:/assets/fonts/JetBrainsMono/ttf/JetBrainsMono.ttf"
    }

}
