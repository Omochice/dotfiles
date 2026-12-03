-- Escaped rather than pasted because the private-use code points get mangled in transport otherwise.
return table.freeze({
    claude = "\u{F06A9}",

    batteryCharging = table.freeze({
        [100] = "\u{F17E2}",
        [90] = "\u{F008B}",
        [80] = "\u{F008A}",
        [70] = "\u{F089E}",
        [60] = "\u{F0089}",
        [50] = "\u{F089D}",
        [40] = "\u{F0088}",
        [30] = "\u{F0087}",
        [20] = "\u{F0086}",
        [10] = "\u{F089C}",
        [0] = "\u{F089C}",
    }),
    batteryChargingUnknown = "\u{F0084}",
    batteryDischarging = table.freeze({
        [100] = "\u{F240}",
        [90] = "\u{F0082}",
        [80] = "\u{F0081}",
        [70] = "\u{F0080}",
        [60] = "\u{F007F}",
        [50] = "\u{F007E}",
        [40] = "\u{F007D}",
        [30] = "\u{F007C}",
        [20] = "\u{F007B}",
        [10] = "\u{F007A}",
        [0] = "\u{F008E}",
    }),
    batteryDischargingUnknown = "\u{F0091}",
})
