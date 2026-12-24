# KiCAD ESP32-REV6.2 Design & Parts List

## Features 
- Pogo pins for the pads BAT+, BAT- and MTCK to allow for the ESP32-C6 to remain modular
- JST Connector allows for battery to also remain modular
- Reverse polarity protection to avoid frying the ESP32 if the battery is plugged in reverse
- All parts are THT to allow for easier manafacturing
- Test pads for debugging with multimeter, verify both battery voltage and ESP32 3v3 power output


![ESP32 REV6.2 board, top view](ESP32-REV6.2.png)


## Board Parts List (Digikey AUS)
| REF| Part | Part Number | QTY | Notes |
| --- | --- | --- | --- | --- |
| J1, J2 | 7-way LOW PROFILE socket, vertical |  [CES-107-01-T-S](https://www.digikey.com.au/en/products/detail/samtec-inc/CES-107-01-T-S/1104167?s=N4IgTCBcDaIMIFEDKBaAjABgOwo2lAKikiALoC%2BQA) | 2 | Allows pogo pins to contact when ESP32 seated |
| J3 | JST PH 2-Way Socket, right angle | [S2B-PH-K-S](https://www.digikey.com.au/en/products/detail/jst-sales-america-inc/S2B-PH-K-S/926626?s=N4IgTCBcDaIMpgEIFoAKAJZBpZcQF0BfIA) | 1 | Check battery polarity against the + and - marks |
| J4, J5 | 3-way socket, right angle | [PPTC031LGBN-RC](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC031LGBN-RC/775897?s=N4IgTCBcDaIApwCoGEAMBmAjAGQOICEA5AWgCVkQBdAXyA) | 2 | Sensor Connections |
| J6, J7, J8 | Spring (pogo) pin | [0914-1-15-20-77-14-11-0](https://www.digikey.com.au/en/products/detail/mill-max-manufacturing-corp/0914-1-15-20-77-14-11-0/5361065?s=N4IgTCBcDaIAwE4CMAWAtEjBWNY5oHYCN0lM4QBdAXyA)| 3 | Mill-Max. Touch BAT+, BAT- and MTCK under the XIAO |
| C1, C2 | 100nF Ceramic, 5mm leads | [K104K15X7RF53H5](https://www.digikey.com/en/products/detail/vishay-beyschlag-draloric-bc-components/K104K15X7RF53H5/2820505?s=N4IgTCBcDaINIEYAMAWRBWAGgdgEoDF0BmACXRAF0BfIA) | 2 | Battery & Button |
| R1 | 1k, 1/4 W | [CF14JT1K00](https://www.digikey.com/en/products/detail/stackpole-electronics-inc/CF14JT1K00/1741314?s=N4IgTCBcDaIMIDECMAWAUgFSQaQAy5AF0BfIA) | 1 | Button RC-Circuit |
| R2, R3 | 200k, 1/4 W | [CF14JT200K](https://www.digikey.com.au/en/products/detail/stackpole-electronics-inc/CF14JT200K/1741338?s=N4IgTCBcDaIMIDECMAWAUgFTABmwaRAF0BfIA) | 2 | Battery divider. 1% parts read more accurately |
| D1 | Schottky diode, 3 A 40 V | [1N5822G](https://www.digikey.com.au/en/products/detail/onsemi/1N5822G/1474217?s=N4IgTCBcDaIIwDkCsAOMYDiIC6BfIA) | 1 | Band goes to the K pad |
| F1 | Resettable fuse, 1.1 A hold, radial through-hole | [MF-R110](https://www.digikey.com.au/en/products/detail/bourns-inc/MF-R110/259970?s=N4IgTCBcDaILIDEC0AlAjGgDCAugXyA) | 1 | Must be fitted for D1 to protect safely. Fits either way round |
| SW1 | 6mm button, 4.3mm high | [B3F-1000](https://www.digikey.com/en/products/detail/aratas-formerly-omron-components/B3F-1000/33150?s=N4IgTCBcDaIEIGYBiBaAjABiyAugXyA)| 1 | Troubleshooting button, wakes ESP32 from deepsleep | 

## Settings to update in Calibration.h after manafacture

```

BUTTON_GPIO = 6
BATTERY_DIVIDER_FITTED= true
BENCH_MODE = false 

```

## Checks after Manafacture
- Clearance between battery divider resistors and the bottom of the ESP32
- Pogo pins have enough contact between the pads on the back of the ESP32
- Reverse polarity protection works correctly
- Verify traces won't interfer with the uFL antenna


### Antenna Checks
- Get average RSSI values on the breadboard
- Get average RSSI values on the PCB
- Compare average values to ensure there isn't any interferance between PCB and the Antenna





