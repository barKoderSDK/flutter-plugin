## 2.0.37-beta.165
- Updated barKoder SDK to 2.0.37-beta.165.
- Beta of barKoder SDK 2.0. Keep 1.x in the apps you ship until 2.0 is officially released.
- Needs a 2.0 license key: 1.x keys don’t work with 2.0. Get a beta key at barkoder.com/trial-beta.
- Template Scan: reads a barcode and the printed text fields around it in one scan, returned as one result (setScanLayout).
- New AR tracking: each box stays on its barcode as the camera moves, through blur and partial cover. The AR is now much faster: barcodes already tracked aren’t decoded on every frame, so each frame only looks for new ones.
- Eight new barcode types: rMQR, Han Xin, Pharmacode (one and two track), UPU 4-State, Canada Post, Royal Mail Mailmark and CEPNet. Off by default; Pharmacode and Han Xin are separate license options.
- New settings for hard to read codes: effort, smart grid and new deblur engines for QR, Data Matrix, PDF417, Aztec and Code 128.
- Auto boost tries harder on the code the user keeps aiming at, and frame candidates show where the scanner still sees a code.
- AI barcode detector: finds every barcode in the camera view, including small, dotted and engraved ones. On by default.
- Drastically improved performance while reading: QR, PDF417, Aztec, MaxiCode and postal codes, crumpled and blurred codes, worn 1D labels, and codes in hard light.
- Far fewer misreads.
- barKoder’s own OCR engine, up to 10× faster: MRZ in real time, and general text in 48 languages.
- Slow speed setting takes about 15% less time per frame.
- The first start on a new device takes a moment longer while the SDK measures the device once.

## 1.7.5
* Updated barKoder SDK to 1.7.5.
* Added result confirmation, with getters: a barcode is returned only after it has been decoded the number of times set with setResultConfirmationCount. Optional: setResultConfirmationMinDurationMs (the minimum time the barcode must stay in view), setResultConfirmationTimeoutMs (the count resets if the barcode isn't decoded for this long) and setResultConfirmationResetOnNewBarcodeMs (the count resets when the camera moves to another barcode).
* Added setExposureCompensationSequence, which cycles the camera through a list of exposure compensation values.
* scanImage no longer takes over startScanning's results, and its Future completes after the callback has run.
* Android: builds with AGP 9 and Gradle 9 (compileSdk 36, Java 17; the app's AGP is used).
* Faster AR mode when many barcodes are in view.
* iOS: added support for the iPhone Duo inner display and the iPhone 18 front camera.
* iOS: faster scanImage on images that hold many barcodes.
* iOS: fixed crashes when stopScanning is called from an AR results callback and when scanImage is called without a licensed config.
* Android: fixed a crash when the scan screen is closed while the camera is still opening.
* Android: fixed a race condition when the camera is opened and closed at the same time, and a crash when config methods are called from two threads concurrently.
* General stability improvements.
* From the decoding library (1.7.5.33):
  * Better reading: a new whole-line reader for UPC / EAN with more reads of blurred codes and their 2- or 5-digit add-ons; damaged or partly cut-off PDF417; DotCode; Micro QR at an angle.
  * DPM mode for QR and Micro QR now works at Normal and Fast speed, and Micro QR DPM works without QR enabled.
  * Fewer misreads: stricter error correction for all 2D codes, and random dots and textures are no longer read as small Data Matrix codes.
  * Decoder fixes for Code 11, Code 39 Full ASCII, MSI, DataBar (14, Limited, Expanded, Stacked), PDF417 and Macro PDF417, Composite, Aztec, and the Postnet, Planet and Japan Post postal codes. The same image now gives the same result on every run.
  * Macro PDF417 results carry the segment info (macro_segment_index, macro_file_id, macro_last_segment).
  * Fixed crashes on very large images and memory errors in the 1D, PDF417 and image-processing code; YUV input is read correctly at all sizes.
  * Fixed an AAMVA crash.
  * Android: fixed a wrong GTIN from DataBar 14 / Limited on 32-bit devices, and swapped red and blue in RGBA_8888 camera frames.
  * Licensing: far fewer repeated license checks and a stable device id. iOS: a restored backup no longer copies the device id to another device, and a server error page (e.g. 503) is no longer taken as the license answer. Android: the device id is no longer empty on some devices, and the saved license answer is no longer wiped on every start on 32-bit devices.
  * Fixed memory leaks in the iOS and Android wrappers, and on Android a crash when the scan area changes during scanning.
  * The native libraries are 20–33 % smaller.

## 1.7.2
* Updated barKoder SDK 1.7.2
* Added setPreviewMirrored setting to control front camera mirroring
* Fixed a scanning issue affecting apps built with Xcode 27
* Minimum supported iOS version is now iOS 15

## 1.7.1
* Updated barKoder SDK 1.7.1
* Added Swift Package Manager (SPM) support
* New AR Mode: matchFilter
* Added roiCenterMark option
* Added Bar Coded Boarding Pass (BCBP) parser
* GS1 Parser overhaul
* QR decoder improvements
* PDF417 bugfixes
* Code 93 zero termination fix
* Improved overall performance and stability
* Code 128 start codes added to result

## 1.6.8
* Updated barKoder SDK 1.6.8
* Default resolution set to Full HD (FHD)
* Added Power Saving Mode
* South African Driver’s Licenses (SADL) parser fix
* Improved overall performance and stability
* Beta: Added Parsers for data in South African IDs and South African Vehicle License Discs

## 1.6.7
* Updated barKoder SDK 1.6.7
* Added OCR
* Added native SDK buttons
* Added sadlImage in result
* Added locationPoints in result
* Added MRZ support for Belgian ID + personal number on some IDs
* Fixed Aztec issue
* Fixed VIN ROI issue

## 1.6.6
* Updated barKoder SDK 1.6.6
* Added setARResultLimit method that sets a limit on the number of results per AR scanning session;
* Added setARContinueScanningOnLimit option to continue scanning even after the limit is reached
* Added setAREmitResultsAtSessionEndOnly option which can emit results only once at session end or when the limit is reached
* New captureImage method that can be used to capture an image of the scanning frame
* Added Centric Scan option (tuning the decoder to scan only in the centre of the screen)
* Added image decrypting and retrieving option to our South African Driver's License parser
* Several fixes regarding Code128 misreads
* Bugfix – DPM mode with VIN mode
* Fixed duplicated Data Matrix results in GS1 Composite mode
* Added UPC with leading zero option
* Rare QR crash fix
* AAMVA parser crash fix
* General stability improvements

## 1.6.5
* Updated barKoder SDK 1.6.5
* Added MaxiCode recognition support
* AR Mode now returns thumbnails and image with overlay
* Added getCurrentZoomFactor method
* MSI Plessey decoding improvement
* OCR performance improvement (up to 200%)
* AAMVA parser specifications updates
* Significant performance improvement for QR Code and Aztec (up to 800%)
* Overall barcode scanning performance improvement (up to 200%)

## 1.6.4
* Updated barKoder SDK 1.6.4
* AR Mode: Real-time scanning of multiple items with smart AR overlays highlighting relevant barcodes. No setup required. It enables advanced AR customization, including behavior modes, overlay styling, gesture controls, and headers.
* Enhanced accuracy and precision for 1D/2D barcode detection and QR Micro code recognition.

## 1.6.3
* Updated barKoder SDK 1.6.3
* Added Postal barcodes
* Added South African Diver's License Parser
* Bug fixes and performance improvements

## 1.6.2
* Updated barKoder SDK 1.6.2
* Camera Switching Option
* Bug fixes and performance improvements

## 1.6.1
* Updated barKoder SDK 1.6.1
* Resolved camera-related issue on certain devices
* Added setVideoStabilization function

## 1.6.0
* SDK 1.6.0
* Added barcodes Databar 14, Databar Limited, Databar Expanded
* setEnableComposite(int)
* setDynamicExposure(intensity: Int)
* setCentricFocusAndExposure(enabled: Bool)
* Added UHD (4K) support
* Added scanningIndicator functions
* setCustomOption(string, int)

## 1.5.6
* Updated barKoder SDK 1.5.6
* Improvements for scanImage
* Now it returns multiple results
* Added dpmMode functions for QR and QR Micro barcodes
* Added ID Document master checksum enabled function
* Code128 safe area fix

## 1.5.5
* Updated barKoder SDK 1.5.5
* Bug fixes and performance improvements

## 1.5.3
* Updated barKoder SDK 1.5.3
* Added scanImage

## 1.5.2
* Implemented barKoder SDK 1.5.2
* "ID Document" (MRZ) has been added as a new symbology
* Images from MRZ scan added in results

## 1.3.1
* Updated barKoder SDK 1.3.1
* Updated code documentation

## 1.2.10
* Updated barKoder SDK 1.2.10
* Bug fixes and performance improvements

## 1.2.8

* Updated barKoder SDK 1.2.8
* Bug fixes and performance improvements

## 1.2.7

* Updated barKoder SDK 1.2.7
* Bug fixes and performance improvements

## 1.2.5

* Updated barKoder SDK 1.2.5
* Added DotCode

## 1.2.4

* Update android SDK to v1.2.4 and iOS SDK to v1.2.4
* Bug fixes and performance improvements

## 1.2.0

* Update android SDK to v1.2.2 and iOS SDK to v1.2.2
* Bug fixes and performance improvements

## 1.1.0

* Update android SDK to v1.2.0 and iOS SDK to v1.2.0
* Bug fixes and performance improvements

## 1.0.1

* Update android SDK to v1.1.9 and iOS SDK to v1.1.7
* Bug fixes and performance improvements

## 1.0.0

* Initial release
