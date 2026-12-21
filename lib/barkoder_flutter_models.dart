import 'dart:convert';
import 'dart:typed_data';

class BarkoderResult {
  List<DecoderResult> decoderResults;
  List<Uint8List>? resultThumbnails;
  Uint8List? resultImage;

  BarkoderResult({
    required this.decoderResults,
    this.resultThumbnails,
    this.resultImage,
  });

  factory BarkoderResult.fromJson(Map<String, dynamic> json) {
    List<DecoderResult> decoderResults = (json['decoderResults'] as List)
        .map((result) => DecoderResult.fromJson(result))
        .toList();
    return BarkoderResult(
      decoderResults: decoderResults,
      resultThumbnails: json['resultThumbnailsAsBase64'] != null
          ? (json['resultThumbnailsAsBase64'] as List<dynamic>)
              .map((thumbnail) => Base64Decoder().convert(thumbnail))
              .toList()
          : null,
      resultImage: json['resultImageAsBase64'] != null
          ? Base64Decoder().convert(json['resultImageAsBase64'])
          : null,
    );
  }

  @override
  String toString() {
    return '{$decoderResults, $resultThumbnails, $resultImage}';
  }
}

class DecoderResult {
  late int barcodeType;
  late String barcodeTypeName;
  late String binaryDataAsBase64;
  late String textualData;
  late bool isMatched;
  String? characterSet;
  Map<String, dynamic>? extra;
  List<MRZImage>? mrzImages;
  List<Map<String, double>>? locationPoints;
  Uint8List? sadlImage;

  DecoderResult({
    required this.barcodeType,
    required this.barcodeTypeName,
    required this.binaryDataAsBase64,
    required this.textualData,
    required this.isMatched,
    this.characterSet,
    this.extra,
    this.mrzImages,
    this.locationPoints,
    this.sadlImage,
  });

  DecoderResult.fromJson(Map<String, dynamic> resultMap) {
    barcodeType = resultMap['barcodeType'];
    barcodeTypeName = resultMap['barcodeTypeName'];
    binaryDataAsBase64 = resultMap['binaryDataAsBase64'];
    textualData = resultMap['textualData'];
    isMatched = resultMap['isMatched'];
    characterSet = resultMap['characterSet'];
    if (resultMap.containsKey('extra')) extra = json.decode(resultMap['extra']);
    if (resultMap.containsKey('mrzImagesAsBase64')) {
      mrzImages = (resultMap['mrzImagesAsBase64'] as List<dynamic>)
          .map((imageData) => MRZImage.fromJson(imageData))
          .toList();
    }
    if (resultMap['locationPoints'] is List) {
      locationPoints = (resultMap['locationPoints'] as List)
          .whereType<Map>()
          .map((p) => {
                'x': (p['x'] as num).toDouble(),
                'y': (p['y'] as num).toDouble(),
              })
          .toList();
    }

    if (resultMap.containsKey('sadlImageAsBase64')) {
      sadlImage = resultMap['sadlImageAsBase64'] != null
          ? Base64Decoder().convert(resultMap['sadlImageAsBase64'])
          : null;
    }
  }

  static List<DecoderResult> fromJsonString(String jsonString) {
    List<dynamic> resultList = json.decode(jsonString);
    return resultList
        .map((resultMap) => DecoderResult.fromJson(resultMap))
        .toList();
  }

  @override
  String toString() {
    return '{$barcodeType, $barcodeTypeName, $binaryDataAsBase64, $textualData, $isMatched, $characterSet, $extra, $mrzImages, $locationPoints, $sadlImage}';
  }
}

class MRZImage {
  final String name;
  final Uint8List value;

  MRZImage({required this.name, required this.value});

  factory MRZImage.fromJson(Map<String, dynamic> json) {
    return MRZImage(
      name: json['name'] as String,
      value: base64Decode(json['base64'] as String),
    );
  }
}

enum BarcodeType {
  aztec,
  aztecCompact,
  qr,
  qrMicro,
  code128,
  code93,
  code39,
  codabar,
  code11,
  msi,
  upcA,
  upcE,
  upcE1,
  ean13,
  ean8,
  pdf417,
  pdf417Micro,
  datamatrix,
  code25,
  interleaved25,
  itf14,
  iata25,
  matrix25,
  datalogic25,
  coop25,
  code32,
  telepen,
  dotcode,
  idDocument,
  databar14,         
  databarLimited,
  databarExpanded,
  postalIMB,
  postnet,
  planet,
  australianPost,
  royalMail,
  kix,
  japanesePost,
  maxiCode,
  ocrText,
  rmqr,
  pharmacode,
  pharmacodeTwoTrack,
  upu4State,
  canadaPost,
  hanXin,
  mailmark,
  cepnet;
}

enum FormattingType { disabled, automatic, gs1, aamva, sadl, bcbp }

enum MsiChecksumType {
  disabled,
  mod10,
  mod11,
  mod1010,
  mod1110,
  mod11IBM,
  mod1110IBM
}

enum Code39ChecksumType { disabled, enabled }

enum Code11ChecksumType { disabled, single, double }

enum DecodingSpeed { fast, normal, slow, rigorous }

enum BarkoderCameraPosition { BACK, FRONT }

enum BarkoderResolution { HD, FHD, UHD }

enum BarkoderRoiCenterMark { none, crosshair, point }

enum BarkoderARMode {
  off,
  interactiveDisabled,
  interactiveEnabled,
  nonInteractive,
  matchFilter
}

enum BarkoderAROverlayRefresh { smooth, normal }

enum BarkoderARLocationType { none, tight, boundingBox }

enum BarkoderARHeaderShowMode { never, always, onSelected }

enum BarkoderScanLayoutAcceptState { waiting, required, complete }

enum BarkoderMLModelType { locator, mrzOcr }

/// How a 1D barcode type is read ([Barkoder.setBarcodeTypeDecodingMethod]); barcode types that aren't 1D ignore it.
/// [automatic] is the SDK's choice (default).
enum BarkoderDecodingMethod { automatic, segmented, line, lineAndSegmented }

/// Global options of the barKoder lib ([Barkoder.setGlobalOption]); they apply to every scanner in the app.
enum BarkoderGlobalOption {
  /// ML locator input size at decoding speed fast: long side in pixels (64-2048, rounded up to 32; 0 = built-in).
  /// Set before the scanner starts.
  mlInputSizeFast(7),

  /// The same at decoding speed normal
  mlInputSizeNormal(8),

  /// The same at decoding speed slow
  mlInputSizeSlow(9),

  /// The same at decoding speed rigorous
  mlInputSizeRigorous(10),

  /// All CPU threads for decoding together (1-64; default 4, at most the cores; 0 = no limit)
  maximumTotalThreads(11);

  const BarkoderGlobalOption(this.value);

  /// The option's number in the barKoder lib
  final int value;
}

class BarkoderErrors {
  static const String barkodeViewNotMountedDesc = "Barkoder is not mounted";
  static const String barkoderViewNotMounted = "0";
  static const String barkoderViewDestroyed = "1";
  static const String invalidResolution = "2";
  static const String threadsLimitNotSet = "3";
  static const String roiNotSet = "4";
  static const String colorNotSet = "5";
  static const String barcodeTypeNotFounded = "6";
  static const String barcodeTypeNotSupported = "7";
  static const String decodingSpeedNotFounded = "8";
  static const String formattingTypeNotFounded = "9";
  static const String lengthRangeNotValid = "10";
  static const String checksumTypeNotFounded = "11";
  static const String barkoderConfigIsNotValid = "12";
}

class BarkoderConfig {
  String? locationLineColor;
  double? locationLineWidth;
  String? roiLineColor;
  double? roiLineWidth;
  String? roiOverlayBackgroundColor;
  String? scanningIndicatorColor;
  double? scanningIndicatorWidth;
  int? scanningIndicatorAnimation;
  bool? scanningIndicatorAlwaysVisible;
  bool? closeSessionOnResultEnabled;
  bool? imageResultEnabled;
  bool? barcodeThumbnailOnResult;
  bool? locationInImageResultEnabled;
  bool? locationInPreviewEnabled;
  bool? pinchToZoomEnabled;
  bool? regionOfInterestVisible;
  BarkoderResolution? barkoderResolution;
  BarkoderRoiCenterMark? roiCenterMark;
  int? powerSavingMode;
  bool? beepOnSuccessEnabled;
  bool? vibrateOnSuccessEnabled;
  bool? enableVINRestrictions;
  int? thresholdBetweenDuplicatesScans;
  bool? showDuplicatesLocations;
  int? resultConfirmationCount;
  int? resultConfirmationTimeoutMs;
  int? resultConfirmationMinDurationMs;
  int? resultConfirmationResetOnNewBarcodeMs;
  double? locationCornerRadius;
  bool? showFrameCandidates;
  bool? autoBoostEnabled;
  DekoderConfig? decoder;
  BarkoderARConfig? arConfig;

  BarkoderConfig(
      {this.locationLineColor,
      this.locationLineWidth,
      this.roiLineColor,
      this.roiLineWidth,
      this.roiOverlayBackgroundColor,
      this.scanningIndicatorColor,
      this.scanningIndicatorWidth,
      this.scanningIndicatorAnimation,
      this.scanningIndicatorAlwaysVisible,
      this.closeSessionOnResultEnabled,
      this.imageResultEnabled,
      this.barcodeThumbnailOnResult,
      this.locationInImageResultEnabled,
      this.locationInPreviewEnabled,
      this.pinchToZoomEnabled,
      this.regionOfInterestVisible,
      this.barkoderResolution,
      this.roiCenterMark,
      this.powerSavingMode,
      this.beepOnSuccessEnabled,
      this.vibrateOnSuccessEnabled,
      this.enableVINRestrictions,
      this.thresholdBetweenDuplicatesScans,
      this.showDuplicatesLocations,
      this.resultConfirmationCount,
      this.resultConfirmationTimeoutMs,
      this.resultConfirmationMinDurationMs,
      this.resultConfirmationResetOnNewBarcodeMs,
      this.locationCornerRadius,
      this.showFrameCandidates,
      this.autoBoostEnabled,
      this.decoder,
      this.arConfig});

  Map<String, dynamic> toJson() {
    Map<String, dynamic> filteredConfigAsJson = {
      "locationLineColor": locationLineColor,
      "locationLineWidth": locationLineWidth,
      "roiLineColor": roiLineColor,
      "roiLineWidth": roiLineWidth,
      "roiOverlayBackgroundColor": roiOverlayBackgroundColor,
      "scanningIndicatorColor": scanningIndicatorColor,
      "scanningIndicatorWidth": scanningIndicatorWidth,
      "scanningIndicatorAnimation": scanningIndicatorAnimation,
      "scanningIndicatorAlwaysVisible": scanningIndicatorAlwaysVisible,
      "closeSessionOnResultEnabled": closeSessionOnResultEnabled,
      "imageResultEnabled": imageResultEnabled,
      "barcodeThumbnailOnResult": barcodeThumbnailOnResult,
      "locationInImageResultEnabled": locationInImageResultEnabled,
      "locationInPreviewEnabled": locationInPreviewEnabled,
      "pinchToZoomEnabled": pinchToZoomEnabled,
      "regionOfInterestVisible": regionOfInterestVisible,
      "barkoderResolution": barkoderResolution?.index,
      "roiCenterMark": roiCenterMark?.index,
      "powerSavingMode": powerSavingMode,
      "beepOnSuccessEnabled": beepOnSuccessEnabled,
      "vibrateOnSuccessEnabled": vibrateOnSuccessEnabled,
      "enableVINRestrictions": enableVINRestrictions,
      "thresholdBetweenDuplicatesScans": thresholdBetweenDuplicatesScans,
      "showDuplicatesLocations": showDuplicatesLocations,
      "resultConfirmationCount": resultConfirmationCount,
      "resultConfirmationTimeoutMs": resultConfirmationTimeoutMs,
      "resultConfirmationMinDurationMs": resultConfirmationMinDurationMs,
      "resultConfirmationResetOnNewBarcodeMs": resultConfirmationResetOnNewBarcodeMs,
      "locationCornerRadius": locationCornerRadius,
      "showFrameCandidates": showFrameCandidates,
      "autoBoostEnabled": autoBoostEnabled,
      "decoder": decoder?.toMap(),
      "arConfig": arConfig?.toJson(),
    };

    filteredConfigAsJson.removeWhere((key, value) => value == null);

    return filteredConfigAsJson;
  }
}

class DekoderConfig {
  BarcodeConfig? aztec;
  BarcodeConfig? aztecCompact;
  QRBarcodeConfig? qr;
  BarcodeConfigWithDpmMode? qrMicro;
  BarcodeConfigWithLength? code128;
  BarcodeConfigWithLength? code93;
  Code39BarcodeConfig? code39;
  BarcodeConfigWithLength? codabar;
  Code11BarcodeConfig? code11;
  MSIBarcodeConfig? msi;
  BarcodeConfig? upcA;
  BarcodeConfig? upcE;
  BarcodeConfig? upcE1;
  BarcodeConfig? ean13;
  BarcodeConfig? ean8;
  BarcodeConfig? pdf417;
  BarcodeConfig? pdf417Micro;
  BarcodeConfigWithDpmMode? datamatrix;
  BarcodeConfig? code25;
  BarcodeConfig? interleaved25;
  BarcodeConfig? itf14;
  BarcodeConfig? iata25;
  BarcodeConfig? matrix25;
  BarcodeConfig? datalogic25;
  BarcodeConfig? coop25;
  BarcodeConfig? code32;
  BarcodeConfig? telepen;
  BarcodeConfig? dotcode;
  IdDocumentBarcodeConfig? idDocument;
  BarcodeConfig? databar14;         
  BarcodeConfig? databarLimited;
  BarcodeConfig? databarExpanded;
  BarcodeConfig? postalIMB;
  BarcodeConfig? postnet;
  BarcodeConfig? planet;
  BarcodeConfig? australianPost;
  BarcodeConfig? royalMail;
  BarcodeConfig? kix;
  BarcodeConfig? japanesePost;
  BarcodeConfig? maxiCode;
  BarcodeConfig? ocrText;
  BarcodeConfig? rmqr;
  BarcodeConfigWithLength? pharmacode;
  BarcodeConfigWithLength? pharmacodeTwoTrack;
  BarcodeConfig? upu4State;
  BarcodeConfig? canadaPost;
  BarcodeConfig? hanXin;
  BarcodeConfig? mailmark;
  BarcodeConfig? cepnet;
  GeneralSettings? general;

  DekoderConfig(
      {this.aztec,
      this.aztecCompact,
      this.qr,
      this.qrMicro,
      this.code128,
      this.code93,
      this.code39,
      this.codabar,
      this.code11,
      this.msi,
      this.upcA,
      this.upcE,
      this.upcE1,
      this.ean13,
      this.ean8,
      this.pdf417,
      this.pdf417Micro,
      this.datamatrix,
      this.code25,
      this.interleaved25,
      this.itf14,
      this.iata25,
      this.matrix25,
      this.datalogic25,
      this.coop25,
      this.code32,
      this.telepen,
      this.dotcode,
      this.idDocument,
      this.databar14,
      this.databarLimited,
      this.databarExpanded,
      this.postalIMB,
      this.postnet,
      this.planet,
      this.australianPost,
      this.royalMail,
      this.kix,
      this.japanesePost,
      this.maxiCode,
      this.ocrText,
      this.rmqr,
      this.pharmacode,
      this.pharmacodeTwoTrack,
      this.upu4State,
      this.canadaPost,
      this.hanXin,
      this.mailmark,
      this.cepnet,
      this.general});

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      'Aztec': aztec?.toMap(),
      'Aztec Compact': aztecCompact?.toMap(),
      'QR': qr?.toMap(),
      'QR Micro': qrMicro?.toMap(),
      'Code 128': code128?.toMap(),
      'Code 93': code93?.toMap(),
      'Code 39': code39?.toMap(),
      'Codabar': codabar?.toMap(),
      'Code 11': code11?.toMap(),
      'MSI': msi?.toMap(),
      'Upc-A': upcA?.toMap(),
      'Upc-E': upcE?.toMap(),
      'Upc-E1': upcE1?.toMap(),
      'Ean-13': ean13?.toMap(),
      'Ean-8': ean8?.toMap(),
      'PDF 417': pdf417?.toMap(),
      'PDF 417 Micro': pdf417Micro?.toMap(),
      'Datamatrix': datamatrix?.toMap(),
      'Code 25': code25?.toMap(),
      'Interleaved 2 of 5': interleaved25?.toMap(),
      'ITF 14': itf14?.toMap(),
      'IATA 25': iata25?.toMap(),
      'Matrix 25': matrix25?.toMap(),
      'Datalogic 25': datalogic25?.toMap(),
      'COOP 25': coop25?.toMap(),
      'Code 32': code32?.toMap(),
      'Telepen': telepen?.toMap(),
      'Dotcode': dotcode?.toMap(),
      'ID Document': idDocument?.toMap(),
      'Databar 14': databar14?.toMap(),
      'Databar Limited': databarLimited?.toMap(),
      'Databar Expanded': databarExpanded?.toMap(),
      'Postal IMB': postalIMB?.toMap(),
      'Postnet': postnet?.toMap(),
      'Planet': planet?.toMap(),
      'Australian Post': australianPost?.toMap(),
      'Royal Mail': royalMail?.toMap(),
      'KIX': kix?.toMap(),
      'Japanese Post': japanesePost?.toMap(),
      'MaxiCode': maxiCode?.toMap(),
      'OCR Text': ocrText?.toMap(),
      'rMQR': rmqr?.toMap(),
      'Pharmacode': pharmacode?.toMap(),
      'Pharmacode Two-Track': pharmacodeTwoTrack?.toMap(),
      'UPU 4-State': upu4State?.toMap(),
      'Canada Post': canadaPost?.toMap(),
      'Han Xin': hanXin?.toMap(),
      'Mailmark': mailmark?.toMap(),
      'CEPNet': cepnet?.toMap(),
      'general': general?.toMap()
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

class BarkoderARConfig {
  BarkoderARMode? arMode;
  int? resultDisappearanceDelayMs;
  double? locationTransitionSpeed;
  BarkoderAROverlayRefresh? overlayRefresh;
  String? selectedLocationColor;
  String? nonSelectedLocationColor;
  double? selectedLocationLineWidth;
  double? nonSelectedLocationLineWidth;
  BarkoderARLocationType? locationType;
  bool? doubleTapToFreezeEnabled;
  bool? imageResultEnabled;
  bool? barcodeThumbnailOnResult;
  int? resultLimit;
  bool? continueScanningOnLimit;
  bool? emitResultsAtSessionEndOnly;
  bool? returnOnlyMatchedResults;
  bool? displayOnlyMatchedResults;
  double? headerHeight;
  BarkoderARHeaderShowMode? headerShowMode;
  double? headerMaxTextHeight;
  double? headerMinTextHeight;
  String? headerTextColorSelected;
  String? headerTextColorNonSelected;
  double? headerHorizontalTextMargin;
  double? headerVerticalTextMargin;
  String? headerTextFormat;
  bool? useGyroscope;
  bool? hideOutsideScanArea;
  double? cornerRadius;
  bool? scanLayoutAutoAccept;
  bool? scanLayoutTextInside;
  double? locationTransitionAcceleration;
  double? locationTransitionDeceleration;
  int? appearDurationMs;
  int? appearStartPercent;
  int? appearCurve;
  double? revealMaxSpeedPercent;
  double? glideMaxJump;
  bool? skipTrackedRegions;
  int? skipRefreshMs;
  int? skipMaxResults;
  double? skipMaxSpeedPercent;
  bool? skipLookWhileMoving;
  bool? showSkippedShade;
  int? predictionMaxMs;
  int? decodingTimeoutMs;

  BarkoderARConfig({
    this.arMode,
    this.resultDisappearanceDelayMs,
    this.locationTransitionSpeed,
    this.overlayRefresh,
    this.selectedLocationColor,
    this.nonSelectedLocationColor,
    this.selectedLocationLineWidth,
    this.nonSelectedLocationLineWidth,
    this.locationType,
    this.doubleTapToFreezeEnabled,
    this.imageResultEnabled,
    this.barcodeThumbnailOnResult,
    this.resultLimit,
    this.continueScanningOnLimit,
    this.emitResultsAtSessionEndOnly,
    this.returnOnlyMatchedResults,
    this.displayOnlyMatchedResults,
    this.headerHeight,
    this.headerShowMode,
    this.headerMaxTextHeight,
    this.headerMinTextHeight,
    this.headerTextColorSelected,
    this.headerTextColorNonSelected,
    this.headerHorizontalTextMargin,
    this.headerVerticalTextMargin,
    this.headerTextFormat,
    this.useGyroscope,
    this.hideOutsideScanArea,
    this.cornerRadius,
    this.scanLayoutAutoAccept,
    this.scanLayoutTextInside,
    this.locationTransitionAcceleration,
    this.locationTransitionDeceleration,
    this.appearDurationMs,
    this.appearStartPercent,
    this.appearCurve,
    this.revealMaxSpeedPercent,
    this.glideMaxJump,
    this.skipTrackedRegions,
    this.skipRefreshMs,
    this.skipMaxResults,
    this.skipMaxSpeedPercent,
    this.skipLookWhileMoving,
    this.showSkippedShade,
    this.predictionMaxMs,
    this.decodingTimeoutMs,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      "arMode": arMode?.index,
      "resultDisappearanceDelayMs": resultDisappearanceDelayMs,
      "locationTransitionSpeed": locationTransitionSpeed,
      "overlayRefresh": overlayRefresh?.index,
      "selectedLocationColor": selectedLocationColor,
      "nonSelectedLocationColor": nonSelectedLocationColor,
      "selectedLocationLineWidth": selectedLocationLineWidth,
      "nonSelectedLocationLineWidth": nonSelectedLocationLineWidth,
      "locationType": locationType?.index,
      "doubleTapToFreezeEnabled": doubleTapToFreezeEnabled,
      "imageResultEnabled": imageResultEnabled,
      "barcodeThumbnailOnResult": barcodeThumbnailOnResult,
      "resultLimit": resultLimit,
      "continueScanningOnLimit": continueScanningOnLimit,
      "emitResultsAtSessionEndOnly": emitResultsAtSessionEndOnly,
      "returnOnlyMatchedResults": returnOnlyMatchedResults,
      "displayOnlyMatchedResults": displayOnlyMatchedResults,
      "headerHeight": headerHeight,
      "headerShowMode": headerShowMode?.index,
      "headerMaxTextHeight": headerMaxTextHeight,
      "headerMinTextHeight": headerMinTextHeight,
      "headerTextColorSelected": headerTextColorSelected,
      "headerTextColorNonSelected": headerTextColorNonSelected,
      "headerHorizontalTextMargin": headerHorizontalTextMargin,
      "headerVerticalTextMargin": headerVerticalTextMargin,
      "headerTextFormat": headerTextFormat,
      "useGyroscope": useGyroscope,
      "hideOutsideScanArea": hideOutsideScanArea,
      "cornerRadius": cornerRadius,
      "scanLayoutAutoAccept": scanLayoutAutoAccept,
      "scanLayoutTextInside": scanLayoutTextInside,
      "locationTransitionAcceleration": locationTransitionAcceleration,
      "locationTransitionDeceleration": locationTransitionDeceleration,
      "appearDurationMs": appearDurationMs,
      "appearStartPercent": appearStartPercent,
      "appearCurve": appearCurve,
      "revealMaxSpeedPercent": revealMaxSpeedPercent,
      "glideMaxJump": glideMaxJump,
      "skipTrackedRegions": skipTrackedRegions,
      "skipRefreshMs": skipRefreshMs,
      "skipMaxResults": skipMaxResults,
      "skipMaxSpeedPercent": skipMaxSpeedPercent,
      "skipLookWhileMoving": skipLookWhileMoving,
      "showSkippedShade": showSkippedShade,
      "predictionMaxMs": predictionMaxMs,
      "decodingTimeoutMs": decodingTimeoutMs,
    };

    json.removeWhere((key, value) => value == null);
    return json;
  }
}

class BarcodeConfig {
  bool? enabled;

  BarcodeConfig({this.enabled});

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {"enabled": enabled};

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

class BarcodeConfigWithLength {
  bool? enabled;
  int? _minLength;
  int? _maxLength;

  BarcodeConfigWithLength({this.enabled});

  BarcodeConfigWithLength.setLengthRange(
      {this.enabled, required int minLength, required int maxLength})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

class MSIBarcodeConfig {
  bool? enabled;
  int? _minLength;
  int? _maxLength;
  MsiChecksumType? checksum;

  MSIBarcodeConfig({this.enabled, this.checksum});

  MSIBarcodeConfig.setLengthRange(
      {this.enabled, required int minLength, required int maxLength, this.checksum})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength,
      "checksum": checksum?.index
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

class Code39BarcodeConfig {
  bool? enabled;
  int? _minLength;
  int? _maxLength;
  Code39ChecksumType? checksum;

  Code39BarcodeConfig({this.enabled, this.checksum});

  Code39BarcodeConfig.setLengthRange(
      {this.enabled, required int minLength, required int maxLength, this.checksum})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength,
      "checksum": checksum?.index
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

class Code11BarcodeConfig {
  bool? enabled;
  int? _minLength;
  int? _maxLength;
  Code11ChecksumType? checksum;

  Code11BarcodeConfig({this.enabled, this.checksum});

  Code11BarcodeConfig.setLengthRange(
      {this.enabled, required int minLength, required int maxLength, this.checksum})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength,
      "checksum": checksum?.index
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

class BarcodeConfigWithDpmMode {
  bool? enabled;
  int? dpmMode;
  int? _minLength;
  int? _maxLength;

  BarcodeConfigWithDpmMode({this.enabled, this.dpmMode});

  BarcodeConfigWithDpmMode.setLengthRange(
      {this.enabled, required int minLength, required int maxLength})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength,
      "dpmMode": dpmMode
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

class QRBarcodeConfig {
  bool? enabled;
  int? dpmMode;
  bool? multiPartMerge;
  int? effort;
  int? smartGrid;
  int? deblur;
  int? _minLength;
  int? _maxLength;

  QRBarcodeConfig(
      {this.enabled,
      this.dpmMode,
      this.multiPartMerge,
      this.effort,
      this.smartGrid,
      this.deblur});

  QRBarcodeConfig.setLengthRange(
      {this.enabled, required int minLength, required int maxLength})
      : _minLength = minLength,
        _maxLength = maxLength;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "minimumLength": _minLength,
      "maximumLength": _maxLength,
      "dpmMode": dpmMode,
      "multiPartMerge": multiPartMerge,
      "effort": effort,
      "smartGrid": smartGrid,
      "deblur": deblur
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setLengthRange(int minLength, int maxLength) {
    _minLength = minLength;
    _maxLength = maxLength;
  }
}

/// Datamatrix settings with the decoding levels. Can be set where a [BarcodeConfigWithDpmMode] is expected
/// ([DekoderConfig.datamatrix]).
class DatamatrixBarcodeConfig extends BarcodeConfigWithDpmMode {
  int? effort;
  int? smartGrid;
  int? deblur;

  DatamatrixBarcodeConfig(
      {bool? enabled, int? dpmMode, this.effort, this.smartGrid, this.deblur})
      : super(enabled: enabled, dpmMode: dpmMode);

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = super.toMap();
    filteredMap.addAll({"effort": effort, "smartGrid": smartGrid, "deblur": deblur});

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

/// PDF417 settings with the decoding levels. Can be set where a [BarcodeConfig] is expected ([DekoderConfig.pdf417]).
class PDF417BarcodeConfig extends BarcodeConfig {
  int? effort;
  int? deblur;

  PDF417BarcodeConfig({bool? enabled, this.effort, this.deblur})
      : super(enabled: enabled);

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = super.toMap();
    filteredMap.addAll({"effort": effort, "deblur": deblur});

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

/// Aztec settings with the decoding levels (they apply to Aztec Compact too). Can be set where a [BarcodeConfig]
/// is expected ([DekoderConfig.aztec]).
class AztecBarcodeConfig extends BarcodeConfig {
  int? smartGrid;
  int? deblur;

  AztecBarcodeConfig({bool? enabled, this.smartGrid, this.deblur})
      : super(enabled: enabled);

  @override
  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = super.toMap();
    filteredMap.addAll({"smartGrid": smartGrid, "deblur": deblur});

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

enum IdDocumentMasterChecksumType { disabled, enabled }

class IdDocumentBarcodeConfig {
  bool? enabled;
  IdDocumentMasterChecksumType? masterChecksum;

  IdDocumentBarcodeConfig({this.enabled, this.masterChecksum});

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "enabled": enabled,
      "masterChecksum": masterChecksum?.index
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }
}

class GeneralSettings {
  int? threadsLimit;
  DecodingSpeed? decodingSpeed;
  double? roiX;
  double? roiY;
  double? roiWidth;
  double? roiHeight;
  FormattingType? formattingType;
  String? encodingCharacterSet;
  String? matchFilter;
  bool? returnOnlyMatchedResults;
  int? maximumResultsCount;
  int? multicodeCachingDuration;
  bool? multicodeCachingEnabled;
  bool? upcEanDeblur;
  bool? enableMisshaped1D;
  int? code128Deblur;
  int? decodingTimeoutMs;
  String? scanLayout;

  GeneralSettings(
      {this.threadsLimit,
      this.decodingSpeed,
      this.roiX,
      this.roiY,
      this.roiWidth,
      this.roiHeight,
      this.formattingType,
      this.encodingCharacterSet,
      this.matchFilter,
      this.returnOnlyMatchedResults,
      this.maximumResultsCount,
      this.multicodeCachingDuration,
      this.multicodeCachingEnabled,
      this.upcEanDeblur,
      this.enableMisshaped1D,
      this.code128Deblur,
      this.decodingTimeoutMs,
      this.scanLayout});

  Map<String, dynamic> toMap() {
    Map<String, dynamic> filteredMap = {
      "maxThreads": threadsLimit,
      "decodingSpeed": decodingSpeed?.index,
      "roi_x": roiX,
      "roi_y": roiY,
      "roi_w": roiWidth,
      "roi_h": roiHeight,
      "formattingType": formattingType?.index,
      "encodingCharacterSet": encodingCharacterSet,
      "matchFilter": matchFilter,
      "returnOnlyMatchedResults": returnOnlyMatchedResults,
      "maximumResultsCount": maximumResultsCount,
      "multicodeCachingDuration": multicodeCachingDuration,
      "multicodeCachingEnabled": multicodeCachingEnabled,
      "upcEanDeblur": upcEanDeblur,
      "enableMisshaped1D": enableMisshaped1D,
      "code128Deblur": code128Deblur,
      "decodingTimeoutMs": decodingTimeoutMs,
      "scanLayout": scanLayout
    };

    filteredMap.removeWhere((key, value) => value == null);

    return filteredMap;
  }

  setROI(double x, double y, double width, double height) {
    roiX = x;
    roiY = y;
    roiWidth = width;
    roiHeight = height;
  }
}

/// The state of the scan layout Reset / Accept buttons, from [Barkoder.onScanLayoutStateChanged].
class BarkoderScanLayoutState {
  /// What Accept can do now.
  late BarkoderScanLayoutAcceptState acceptState;

  /// Whether something of a label is read, so Reset has something to drop.
  late bool canReset;

  /// The fields confirmed so far.
  late int fieldsRead;

  /// All the layout's fields.
  late int fieldCount;

  /// The ids of the required fields not read yet.
  late List<String> missing;

  /// The label collected so far (a layout result), or null.
  DecoderResult? label;

  BarkoderScanLayoutState.fromJson(Map<String, dynamic> stateMap) {
    acceptState = BarkoderScanLayoutAcceptState.values[stateMap['acceptState'] ?? 0];
    canReset = stateMap['canReset'] ?? false;
    fieldsRead = stateMap['fieldsRead'] ?? 0;
    fieldCount = stateMap['fieldCount'] ?? 0;
    missing = List<String>.from(stateMap['missing'] ?? []);
    label = stateMap['label'] != null ? DecoderResult.fromJson(stateMap['label']) : null;
  }
}

/// The result of an ML model call: the SDK's number and its error text.
class BarkoderMLModelResult {
  /// The SDK's number: an index, a count, 0 for success, or a negative value when the call was refused.
  late int result;

  /// Why the call was refused; empty when it wasn't.
  late String error;

  BarkoderMLModelResult.fromMap(Map<dynamic, dynamic> resultMap) {
    result = resultMap['result'];
    error = resultMap['error'] ?? '';
  }

  @override
  String toString() {
    return '{$result, $error}';
  }
}
