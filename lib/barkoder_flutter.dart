import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart';
import 'dart:convert';

import 'barkoder_flutter_models.dart';

export 'barkoder_flutter_models.dart';
export 'barkoder_flutter_view.dart';

class Barkoder {
  static const MethodChannel _methodChannel = MethodChannel('barkoder_flutter');

  static final Stream<dynamic> _scanningResultsStream =
      const EventChannel('barkoder_flutter_scanningResultsEvent')
          .receiveBroadcastStream();

  static final Stream<dynamic> _uiEventsStream =
      const EventChannel('barkoder_flutter_uiEvents')
          .receiveBroadcastStream();

  StreamSubscription<dynamic>? _scanningResultsStreamSubscription;
  StreamSubscription<dynamic>? _uiEventsSubscription;
  StreamSubscription<dynamic>? _scanLayoutStateSubscription;

  bool _isBarkoderViewNotMounted = true;

  Barkoder() {
    _isBarkoderViewNotMounted = false;
  }

  void releaseBarkoder() {
    _isBarkoderViewNotMounted = true;
    _uiEventsSubscription?.cancel();
    _uiEventsSubscription = null;
    _scanLayoutStateSubscription?.cancel();
    _scanLayoutStateSubscription = null;
  }

  /// Registers a callback to handle the Close Button tap event during scanning.
  /// 
  /// [handler]: Function to execute when the Close Button is pressed.
  /// 
  /// Example usage:
  /// ```dart
  /// _barkoder.onCloseButtonTapped(() {
  ///   print('Close button tapped');
  /// });
  /// ```
  void onCloseButtonTapped(VoidCallback handler) {
    _uiEventsSubscription?.cancel();
    _uiEventsSubscription = _uiEventsStream.listen((event) {
      if (event == 'closeButtonTapped') {
        handler();
      }
    });
  }

  /// Retrieves the maximum available zoom factor for the device's camera.
  ///
  /// Returns a [Future] that completes with the maximum zoom factor.
  ///
  /// Example usage:
  /// ```dart
  /// double maxZoom = await getMaxZoomFactor();
  /// print('Maximum zoom factor: $maxZoom');
  /// ```
  Future<double> getMaxZoomFactor() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel
        .invokeMethod('getMaxZoomFactor')
        .then((zoomFactor) => zoomFactor as double);
  }

  /// Retrieves the current zoom factor for the device's camera.
  ///
  /// Returns a [Future] that completes with the current zoom factor.
  ///
  /// Example usage:
  /// ```dart
  /// double currentZoom = await getCurrentZoomFactor();
  /// print('Current zoom factor: $currentZoom');
  /// ```
  Future<double> getCurrentZoomFactor() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel
        .invokeMethod('getCurrentZoomFactor')
        .then((zoomFactor) => zoomFactor as double);
  }

  /// Sets the zoom factor for the device's camera, adjusting the level of zoom during barcode scanning.
  ///
  /// [zoomFactor]: The zoom factor to set.
  ///
  /// Example usage:
  /// ```dart
  /// double zoom = 2.0;
  /// await setZoomFactor(zoom);
  /// print('Zoom factor set to: $zoom');
  /// ```
  Future<void> setZoomFactor(double zoomFactor) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setZoomFactor', zoomFactor);
  }

  /// Checks whether the device has a built-in flash (torch) that can be used for illumination during barcode scanning.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the flash is available.
  ///
  /// Example usage:
  /// ```dart
  /// bool flashAvailable = await _barkoder.isFlashAvailable();
  /// print('Flash available: $flashAvailable');
  /// ```
  Future<bool> isFlashAvailable() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel
        .invokeMethod('isFlashAvailable')
        .then((isAvailable) => isAvailable as bool);
  }

  /// Enables or disables the device's flash (torch) for illumination during barcode scanning.
  ///
  /// [enabled]: A boolean indicating whether to enable the flash.
  ///
  /// Example usage:
  /// ```dart
  /// bool flashEnabled = true;
  /// await _barkoder.setFlashEnabled(flashEnabled);
  /// print('Flash enabled: $flashEnabled');
  /// ```
  Future<void> setFlashEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setFlashEnabled', enabled);
  }

  /// Controls whether the front camera preview is horizontally mirrored.
  ///
  /// [mirrored]: A boolean indicating whether to mirror the front camera preview.
  ///
  /// Example usage:
  /// ```dart
  /// bool mirrored = true;
  /// await _barkoder.setPreviewMirrored(mirrored);
  /// print('Preview mirrored: $mirrored');
  /// ```
  Future<void> setPreviewMirrored(bool mirrored) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setPreviewMirrored', mirrored);
  }

  /// Retrieves whether the front camera preview is horizontally mirrored.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the front camera preview is mirrored.
  ///
  /// Example usage:
  /// ```dart
  /// bool mirrored = await _barkoder.isPreviewMirrored();
  /// print('Preview mirrored: $mirrored');
  /// ```
  Future<bool> isPreviewMirrored() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel
        .invokeMethod('isPreviewMirrored')
        .then((mirrored) => mirrored as bool);
  }

  /// Starts the camera.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.startCamera();
  /// print('Camera started successfully');
  /// ```
  Future<void> startCamera() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('startCamera');
  }

  /// Initiates the barcode scanning process, allowing the application to detect and decode barcodes from the device's camera feed.
  ///
  /// [resultsCallback]: A function to handle the scanning results.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.startScanning((result) {
  ///   _updateState(result, false);
  /// });
  /// print('Scanning started');
  /// ```
  Future<void> startScanning(void Function(BarkoderResult) resultsCallback) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    _clearScanningResultsStreamSubscription();
    _scanningResultsStreamSubscription =
        _scanningResultsStream.listen((result) {
      BarkoderResult barkoderResult =
          BarkoderResult.fromJson(json.decode(result));
      resultsCallback(
          barkoderResult); // Pass the BarkoderResult to the callback
    });

    return _methodChannel.invokeMethod('startScanning');
  }

  /// Halts the barcode scanning process, stopping the camera from capturing and processing barcode information.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.stopScanning();
  /// print('Scanning stopped');
  /// ```
  Future<void> stopScanning() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    _clearScanningResultsStreamSubscription();
    return _methodChannel.invokeMethod('stopScanning');
  }

  /// Temporarily suspends the barcode scanning process, pausing the camera feed without completely stopping the scanning session.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.pauseScanning();
  /// print('Scanning paused');
  /// ```
  Future<void> pauseScanning() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    _clearScanningResultsStreamSubscription();
    return _methodChannel.invokeMethod('pauseScanning');
  }

  /// Freezes the current AR scanning session by capturing a still image from the camera feed.
  /// Use only when AR mode is enabled to temporarily freeze the view while keeping overlays visible.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.freezeScanning();
  /// print('Scanning frozen');
  /// ```
  Future<void> freezeScanning() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('freezeScanning');
  }

  /// Unfreezes the AR scanning session by removing the still image and reactivating the camera and overlays.
  /// Use only when AR mode is enabled to restore the live AR view and continue scanning.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.unfreezeScanning();
  /// print('Scanning unfrozen');
  /// ```
  Future<void> unfreezeScanning() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('unfreezeScanning');
  }

  /// Captures the latest camera frame
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.captureImage();
  /// print('Image captured');
  /// ```
  Future<void> captureImage() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('captureImage');
  }

  /// Scan from base64 image string.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.scanImage((result) {
  ///   _updateState(result, false);
  /// });
  /// print('Scan image called');
  /// ```
  Future<void> scanImage(
    void Function(BarkoderResult) resultsCallback,
    String base64image,
  ) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    // The image result is this call's own reply, so startScanning's results callback keeps getting the camera results
    final String? result =
        await _methodChannel.invokeMethod<String>('scanImage', base64image);
    if (result != null) {
      resultsCallback(BarkoderResult.fromJson(json.decode(result)));
    }
  }

  /// Retrieves the hexadecimal color code representing the line color used to indicate the location of detected barcodes.
  ///
  /// Returns a [Future] that completes with the color of the location line in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String lineColor = await _barkoder.getLocationLineColorHex();
  /// print('Location line color: $lineColor');
  /// ```
  Future<String> get getLocationLineColorHex async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getLocationLineColorHex');
  }

  /// Sets the color of the lines used to indicate the location of detected barcodes on the camera feed.
  ///
  /// [hexColor]: The color to set for the location line in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String lineColor = '#FF0000'; // Red color
  /// _barkoder.setLocationLineColor(lineColor);
  /// print('Location line color set to: $lineColor');
  /// ```
  Future<void> setLocationLineColor(String hexColor) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setLocationLineColor', hexColor);
  }

  /// Retrieves the current width setting for the lines indicating the location of detected barcodes on the camera feed.
  ///
  /// Returns a [Future] that completes with the width of the location line.
  ///
  /// Example usage:
  /// ```dart
  /// double lineWidth = await _barkoder.getLocationLineWidth();
  /// print('Location line width: $lineWidth');
  /// ```
  Future<double> get getLocationLineWidth async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getLocationLineWidth');
  }

  /// Sets the width of the lines indicating the location of detected barcodes on the camera feed.
  ///
  /// [lineWidth]: The width to set for the location line.
  ///
  /// Example usage:
  /// ```dart
  /// double lineWidth = 2.0;
  /// _barkoder.setLocationLineWidth(lineWidth);
  /// print('Location line width set to: $lineWidth');
  /// ```
  Future<void> setLocationLineWidth(double lineWidth) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setLocationLineWidth', lineWidth);
  }

  /// Retrieves the hexadecimal color code representing the line color of the Region of Interest (ROI) on the camera preview.
  ///
  /// Returns a [Future] that completes with the color of the ROI line in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String lineColor = await _barkoder.getRoiLineColorHex();
  /// print('ROI line color: $lineColor');
  /// ```
  Future<String> get getRoiLineColorHex async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getRoiLineColorHex');
  }

  /// Sets the width of the lines outlining the Region of Interest (ROI) for barcode scanning on the camera feed.
  ///
  /// [hexColor]: The color to set for the ROI line in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String lineColor = '#00FF00'; // Green color
  /// _barkoder.setRoiLineColor(lineColor);
  /// print('ROI line color set to: $lineColor');
  /// ```
  Future<void> setRoiLineColor(String hexColor) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRoiLineColor', hexColor);
  }

  /// Retrieves the current width setting for the lines outlining the Region of Interest (ROI) on the camera preview.
  ///
  /// Returns a [Future] that completes with the width of the ROI line.
  ///
  /// Example usage:
  /// ```dart
  /// double lineWidth = await _barkoder.getRoiLineWidth();
  /// print('ROI line width: $lineWidth');
  /// ```
  Future<double> get getRoiLineWidth async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getRoiLineWidth');
  }

  /// Sets the width of the region of interest (ROI) line.
  ///
  /// [lineWidth]: The width to set for the ROI line.
  ///
  /// Example usage:
  /// ```dart
  /// double lineWidth = 2.0;
  /// _barkoder.setRoiLineWidth(lineWidth);
  /// print('ROI line width set to: $lineWidth');
  /// ```
  Future<void> setRoiLineWidth(double lineWidth) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRoiLineWidth', lineWidth);
  }

  /// Retrieves the hexadecimal color code representing the background color of the overlay within the Region of Interest (ROI) on the camera preview.
  ///
  /// Returns a [Future] that completes with the background color of the ROI overlay in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String backgroundColor = await _barkoder.getRoiOverlayBackgroundColorHex();
  /// print('ROI overlay background color: $backgroundColor');
  /// ```
  Future<String> get getRoiOverlayBackgroundColorHex async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getRoiOverlayBackgroundColorHex');
  }

  /// Sets the background color of the overlay within the Region of Interest (ROI) for barcode scanning on the camera feed.
  ///
  /// [hexColor]: The color to set for the ROI overlay background in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// String backgroundColor = '#FFA500'; // Orange color
  /// _barkoder.setRoiOverlayBackgroundColor(backgroundColor);
  /// print('ROI overlay background color set to: $backgroundColor');
  /// ```
  Future<void> setRoiOverlayBackgroundColor(String hexColor) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setRoiOverlayBackgroundColor', hexColor);
  }

  /// Checks if the session is closed on result enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the session is closed on result enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool closeSessionEnabled = await _barkoder.isCloseSessionOnResultEnabled;
  /// print('Close session on result enabled: $closeSessionEnabled');
  /// ```
  Future<bool> get isCloseSessionOnResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isCloseSessionOnResultEnabled');
  }

  /// Enables or disables the automatic closing of the scanning session upon detecting a barcode result.
  ///
  /// [enabled]: A boolean indicating whether to enable closing the session on result.
  ///
  /// Example usage:
  /// ```dart
  /// bool closeSessionEnabled = true;
  /// _barkoder.setCloseSessionOnResultEnabled(closeSessionEnabled);
  /// print('Close session on result enabled: $closeSessionEnabled');
  /// ```
  Future<void> setCloseSessionOnResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setCloseSessionOnResultEnabled', enabled);
  }

  /// Checks if image result is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether image result is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool imageResultEnabled = await _barkoder.isImageResultEnabled;
  /// print('Image result enabled: $imageResultEnabled');
  /// ```
  Future<bool> get isImageResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isImageResultEnabled');
  }

  /// Enables or disables the capturing and processing of image data when a barcode is successfully detected.
  ///
  /// [enabled]: A boolean indicating whether to enable image result.
  ///
  /// Example usage:
  /// ```dart
  /// bool imageResultEnabled = true;
  /// _barkoder.setImageResultEnabled(imageResultEnabled);
  /// print('Image result enabled: $imageResultEnabled');
  /// ```
  Future<void> setImageResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setImageResultEnabled', enabled);
  }

  /// Checks if location in image result is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether location in image result is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool locationInImageResultEnabled = await _barkoder.isLocationInImageResultEnabled;
  /// print('Location in image result enabled: $locationInImageResultEnabled');
  /// ```
  Future<bool> get isLocationInImageResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isLocationInImageResultEnabled');
  }

  /// Enables or disables the inclusion of barcode location information within the image data result.
  ///
  /// [enabled]: A boolean indicating whether to enable location in image result.
  ///
  /// Example usage:
  /// ```dart
  /// bool locationInImageResultEnabled = true;
  /// _barkoder.setLocationInImageResultEnabled(locationInImageResultEnabled);
  /// print('Location in image result enabled: $locationInImageResultEnabled');
  /// ```
  Future<void> setLocationInImageResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setLocationInImageResultEnabled', enabled);
  }

  /// Retrieves the region of interest (ROI).
  ///
  /// Returns a [Future] that completes with a list of doubles representing the region of interest [left, top, width, height].
  ///
  /// Example usage:
  /// ```dart
  /// List<double> roi = await _barkoder.getRegionOfInterest;
  /// print('Region of interest: $roi');
  /// ```
  Future<List<double>> get getRegionOfInterest async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getRegionOfInterest')
        .then((value) {
      return List.from(value);
    });
  }

  /// Defines the Region of Interest (ROI) on the camera preview for barcode scanning, specifying an area where the application focuses on detecting barcodes.
  ///
  /// [left]: The left coordinate of the ROI.
  /// [top]: The top coordinate of the ROI.
  /// [width]: The width of the ROI in percentage.
  /// [height]: The height of the ROI in percentage.
  ///
  /// Example usage:
  /// ```dart
  /// double left = 10.0;
  /// double top = 10.0;
  /// double width = 80.0;
  /// double height = 8.0;
  /// _barkoder.setRegionOfInterest(left, top, width, height);
  /// print('Region of interest set');
  /// ```
  Future<void> setRegionOfInterest(
      double left, double top, double width, double height) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRegionOfInterest',
        {'left': left, 'top': top, 'width': width, 'height': height});
  }

  /// Retrieves the threads limit.
  ///
  /// Returns a [Future] that completes with an integer representing the threads limit.
  ///
  /// Example usage:
  /// ```dart
  /// int threadsLimit = await _barkoder.getThreadsLimit;
  /// print('Threads limit: $threadsLimit');
  /// ```
  Future<int> get getThreadsLimit async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getThreadsLimit');
  }

  /// Sets the threads limit.
  ///
  /// [threadsLimit]: The number of threads to set as the limit.
  ///
  /// Example usage:
  /// ```dart
  /// int threadsLimit = 2;
  /// _barkoder.setThreadsLimit(threadsLimit);
  /// print('Threads limit set to: $threadsLimit');
  /// ```
  Future<void> setThreadsLimit(int threadsLimit) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setThreadsLimit', threadsLimit);
  }

  /// Checks if location in preview is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether location in preview is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool locationInPreviewEnabled = await _barkoder.isLocationInPreviewEnabled;
  /// print('Location in preview enabled: $locationInPreviewEnabled');
  /// ```
  Future<bool> get isLocationInPreviewEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isLocationInPreviewEnabled');
  }

  /// Enables or disables the display of barcode location information on the camera preview.
  ///
  /// [enabled]: A boolean indicating whether to enable location in preview.
  ///
  /// Example usage:
  /// ```dart
  /// bool locationInPreviewEnabled = true;
  /// _barkoder.setLocationInPreviewEnabled(locationInPreviewEnabled);
  /// print('Location in preview enabled: $locationInPreviewEnabled');
  /// ```
  Future<void> setLocationInPreviewEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setLocationInPreviewEnabled', enabled);
  }

  /// Checks if pinch to zoom is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether pinch to zoom is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool pinchToZoomEnabled = await _barkoder.isPinchToZoomEnabled;
  /// print('Pinch to zoom enabled: $pinchToZoomEnabled');
  /// ```
  Future<bool> get isPinchToZoomEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isPinchToZoomEnabled');
  }

  /// Enables or disables the pinch-to-zoom feature for adjusting the zoom level during barcode scanning.
  ///
  /// [enabled]: A boolean indicating whether to enable pinch to zoom.
  ///
  /// Example usage:
  /// ```dart
  /// bool pinchToZoomEnabled = true;
  /// _barkoder.setPinchToZoomEnabled(pinchToZoomEnabled);
  /// print('Pinch to zoom enabled: $pinchToZoomEnabled');
  /// ```
  Future<void> setPinchToZoomEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setPinchToZoomEnabled', enabled);
  }

  /// Checks if the region of interest (ROI) is visible.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the ROI is visible.
  ///
  /// Example usage:
  /// ```dart
  /// bool roiVisible = await _barkoder.isRegionOfInterestVisible;
  /// print('Region of interest visible: $roiVisible');
  /// ```
  Future<bool> get isRegionOfInterestVisible async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isRegionOfInterestVisible');
  }

  /// Sets the visibility of the Region of Interest (ROI) on the camera preview.
  ///
  /// [visible]: A boolean indicating whether to make the ROI visible.
  ///
  /// Example usage:
  /// ```dart
  /// bool roiVisible = true;
  /// await _barkoder.setRegionOfInterestVisible(roiVisible);
  /// print('Region of interest set to visible: $roiVisible');
  /// ```
  Future<void> setRegionOfInterestVisible(bool visible) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRegionOfInterestVisible', visible);
  }

  /// Retrieves the resolution for barcode scanning.
  ///
  /// Returns a [Future] that completes with a BarkoderResolution enum value.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderResolution resolution = await _barkoder.getBarkoderResolution;
  /// print('Barkoder resolution: $resolution');
  /// ```
  Future<BarkoderResolution> get getBarkoderResolution async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getBarkoderResolution')
        .then((index) {
      return BarkoderResolution.values[index];
    });
  }

  /// Sets the resolution for barcode scanning.
  ///
  /// [resolution]: The BarkoderResolution enum value to set.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderResolution resolution = BarkoderResolution.HIGH;
  /// await _barkoder.setBarkoderResolution(resolution);
  /// print('Barkoder resolution set to: $resolution');
  /// ```
  Future<void> setBarkoderResolution(BarkoderResolution resolution) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setBarkoderResolution', resolution.index);
  }

  /// Sets the style of the visual marker drawn at the center of the Region of Interest (ROI).
  ///
  /// [roiCenterMark]: The BarkoderRoiCenterMark enum value to set.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderRoiCenterMark roiCenterMark = BarkoderRoiCenterMark.crosshair;
  /// await _barkoder.setRoiCenterMark(roiCenterMark);
  /// print('ROI center mark set to: $roiCenterMark');
  /// ```
  Future<void> setRoiCenterMark(BarkoderRoiCenterMark roiCenterMark) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRoiCenterMark', roiCenterMark.index);
  }

  /// Retrieves the style of the visual marker drawn at the center of the Region of Interest (ROI).
  ///
  /// Returns a [Future] that completes with a [BarkoderRoiCenterMark] enum value.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderRoiCenterMark roiCenterMark = await _barkoder.getRoiCenterMark();
  /// print('ROI center mark: $roiCenterMark');
  /// ```
  Future<BarkoderRoiCenterMark> getRoiCenterMark() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final index = await _methodChannel.invokeMethod('getRoiCenterMark');
    return BarkoderRoiCenterMark.values[index];
  }

  /// Retrieves the value indicating whether a beep sound is played on successful barcode scanning.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether beep on success is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool beepOnSuccessEnabled = await _barkoder.isBeepOnSuccessEnabled;
  /// print('Beep on success enabled: $beepOnSuccessEnabled');
  /// ```
  Future<bool> get isBeepOnSuccessEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isBeepOnSuccessEnabled');
  }

  /// Enables or disables the audible beep sound upon successfully decoding a barcode.
  ///
  /// [enabled]: A boolean indicating whether to enable beep on success.
  ///
  /// Example usage:
  /// ```dart
  /// bool beepOnSuccessEnabled = true;
  /// await _barkoder.setBeepOnSuccessEnabled(beepOnSuccessEnabled);
  /// print('Beep on success enabled: $beepOnSuccessEnabled');
  /// ```
  Future<void> setBeepOnSuccessEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setBeepOnSuccessEnabled', enabled);
  }

  /// Retrieves the value indicating whether vibration is enabled on successful barcode scanning.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether vibrate on success is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool vibrateOnSuccessEnabled = await _barkoder.isVibrateOnSuccessEnabled;
  /// print('Vibrate on success enabled: $vibrateOnSuccessEnabled');
  /// ```
  Future<bool> get isVibrateOnSuccessEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isVibrateOnSuccessEnabled');
  }

  /// Enables or disables the device vibration upon successfully decoding a barcode..
  ///
  /// [enabled]: A boolean indicating whether to enable vibrate on success.
  ///
  /// Example usage:
  /// ```dart
  /// bool vibrateOnSuccessEnabled = true;
  /// await _barkoder.setVibrateOnSuccessEnabled(vibrateOnSuccessEnabled);
  /// print('Vibrate on success enabled: $vibrateOnSuccessEnabled');
  /// ```
  Future<void> setVibrateOnSuccessEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setVibrateOnSuccessEnabled', enabled);
  }

  /// Sets whether to show log messages.
  ///
  /// [show]: A boolean indicating whether to show log messages.
  ///
  /// Example usage:
  /// ```dart
  /// bool showLogs = true;
  /// _barkoder.showLogMessages(showLogs);
  /// print('Log messages visibility set to: $showLogs');
  /// ```
  Future<void> showLogMessages(bool show) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('showLogMessages', show);
  }

  /// Retrieves whether multi-code caching is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether multicode caching is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool multicodeCachingEnabled = await _barkoder.getMulticodeCachingEnabled;
  /// print('Multicode caching enabled: $multicodeCachingEnabled');
  /// ```
  Future<bool> get getMulticodeCachingEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMulticodeCachingEnabled');
  }

  /// Sets whether multi-code caching is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable multicode caching.
  ///
  /// Example usage:
  /// ```dart
  /// bool multicodeCachingEnabled = true;
  /// await _barkoder.setMulticodeCachingEnabled(multicodeCachingEnabled);
  /// print('Multicode caching enabled: $multicodeCachingEnabled');
  /// ```
  Future<void> setMulticodeCachingEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setMulticodeCachingEnabled', enabled);
  }

  /// Retrieves the caching duration (in milliseconds) for multi-code results.
  ///
  /// Returns a [Future] that completes with an integer representing the multicode caching duration in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// int cachingDuration = await _barkoder.getMulticodeCachingDuration;
  /// print('Multicode caching duration: $cachingDuration');
  /// ```
  Future<int> get getMulticodeCachingDuration async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMulticodeCachingDuration');
  }

  /// Sets the caching duration (in milliseconds) for multi-code results.
  ///
  /// [multicodeCachingDuration]: An integer representing the multicode caching duration in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// int cachingDuration = 5000; // 5 seconds
  /// await _barkoder.setMulticodeCachingDuration(cachingDuration);
  /// print('Multicode caching duration set to: $cachingDuration');
  /// ```
  Future<void> setMulticodeCachingDuration(int multicodeCachingDuration) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setMulticodeCachingDuration', multicodeCachingDuration);
  }

  /// Sets whether to enable barcode thumbnail on result.
  ///
  /// [enabled]: A boolean indicating whether to enable barcode thumbnail on result.
  ///
  /// Example usage:
  /// ```dart
  /// bool thumbnailEnabled = true;
  /// await _barkoder.setBarcodeThumbnailOnResultEnabled(thumbnailEnabled);
  /// print('Barcode thumbnail on result enabled: $thumbnailEnabled');
  /// ```
  Future<void> setBarcodeThumbnailOnResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setBarcodeThumbnailOnResultEnabled', enabled);
  }

  /// Checks if the barcode thumbnail on result is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether barcode thumbnail on result is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool thumbnailEnabled = await _barkoder.isBarcodeThumbnailOnResultEnabled;
  /// print('Barcode thumbnail on result enabled: $thumbnailEnabled');
  /// ```
  Future<bool> get isBarcodeThumbnailOnResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('isBarcodeThumbnailOnResultEnabled');
  }

  /// Sets the threshold between duplicate scans.
  ///
  /// [thresholdBetweenDuplicatesScans]: An integer representing the threshold in seconds between duplicate scans.
  ///
  /// Example usage:
  /// ```dart
  /// int threshold = 1; // 100 milliseconds
  /// _barkoder.setThresholdBetweenDuplicatesScans(threshold);
  /// print('Threshold between duplicate scans set to: $threshold milliseconds');
  /// ```
  Future<void> setThresholdBetweenDuplicatesScans(
      int thresholdBetweenDuplicatesScans) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setThresholdBetweenDuplicatesScans', thresholdBetweenDuplicatesScans);
  }

  /// Sets how many times the same barcode must be detected before it is returned.
  ///
  /// [resultConfirmationCount]: An integer representing the required number of detections. Default value is 1.
  ///
  /// Example usage:
  /// ```dart
  /// int count = 3;
  /// _barkoder.setResultConfirmationCount(count);
  /// print('Result confirmation count set to: $count');
  /// ```
  Future<void> setResultConfirmationCount(int resultConfirmationCount) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setResultConfirmationCount', resultConfirmationCount);
  }

  /// Sets the time window in which the confirmation detections of the same barcode must occur.
  ///
  /// [resultConfirmationTimeoutMs]: An integer representing the time window in milliseconds. Default value is 3000.
  ///
  /// Example usage:
  /// ```dart
  /// int timeout = 3000; // 3 seconds
  /// _barkoder.setResultConfirmationTimeoutMs(timeout);
  /// print('Result confirmation timeout set to: $timeout milliseconds');
  /// ```
  Future<void> setResultConfirmationTimeoutMs(int resultConfirmationTimeoutMs) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setResultConfirmationTimeoutMs', resultConfirmationTimeoutMs);
  }

  /// Sets the minimum time a barcode must stay in view before it is returned.
  ///
  /// [resultConfirmationMinDurationMs]: An integer representing the minimum time in milliseconds. Default value is 0.
  ///
  /// Example usage:
  /// ```dart
  /// int minDuration = 500; // 0.5 seconds
  /// _barkoder.setResultConfirmationMinDurationMs(minDuration);
  /// print('Result confirmation minimum duration set to: $minDuration milliseconds');
  /// ```
  Future<void> setResultConfirmationMinDurationMs(
      int resultConfirmationMinDurationMs) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setResultConfirmationMinDurationMs', resultConfirmationMinDurationMs);
  }

  /// Retrieves the threshold between duplicate scans.
  ///
  /// Returns a [Future] that completes with an integer representing the threshold between duplicate scans.
  ///
  /// Example usage:
  /// ```dart
  /// int threshold = await _barkoder.getThresholdBetweenDuplicatesScans;
  /// print('Threshold between duplicate scans: $threshold milliseconds');
  /// ```
  Future<int> get getThresholdBetweenDuplicatesScans async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getThresholdBetweenDuplicatesScans');
  }

  /// Retrieves how many times the same barcode must be detected before it is returned.
  ///
  /// Returns a [Future] that completes with an integer representing the result confirmation count.
  ///
  /// Example usage:
  /// ```dart
  /// int count = await _barkoder.getResultConfirmationCount;
  /// print('Result confirmation count: $count');
  /// ```
  Future<int> get getResultConfirmationCount async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getResultConfirmationCount');
  }

  /// Retrieves the time window in which the confirmation detections of the same barcode must occur.
  ///
  /// Returns a [Future] that completes with an integer representing the result confirmation timeout in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// int timeout = await _barkoder.getResultConfirmationTimeoutMs;
  /// print('Result confirmation timeout: $timeout milliseconds');
  /// ```
  Future<int> get getResultConfirmationTimeoutMs async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getResultConfirmationTimeoutMs');
  }

  /// Retrieves the minimum time a barcode must stay in view before it is returned.
  ///
  /// Returns a [Future] that completes with an integer representing the result confirmation minimum duration in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// int minDuration = await _barkoder.getResultConfirmationMinDurationMs;
  /// print('Result confirmation minimum duration: $minDuration milliseconds');
  /// ```
  Future<int> get getResultConfirmationMinDurationMs async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getResultConfirmationMinDurationMs');
  }

//endregion BarkoderConfig APIs

//region Barkoder APIs

  /// Checks if a specific barcode type is enabled.
  ///
  /// [type]: The BarcodeType to check.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the specified barcode type is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// BarcodeType type = BarcodeType.code128;
  /// bool isEnabled = await _barkoder.isBarcodeTypeEnabled(type);
  /// print('Barcode type $type is enabled: $isEnabled');
  /// ```
  Future<bool> isBarcodeTypeEnabled(BarcodeType type) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod(
        'isBarcodeTypeEnabled', type.index);
  }

  /// Sets whether a specific barcode type is enabled.
  ///
  /// [type]: The BarcodeType to enable or disable.
  /// [enabled]: A boolean indicating whether to enable or disable the specified barcode type.
  ///
  /// Example usage:
  /// ```dart
  /// BarcodeType type = BarcodeType.code128;
  /// bool isEnabled = true;
  /// _barkoder.setBarcodeTypeEnabled(type, isEnabled);
  /// print('Barcode type $type set to enabled: $isEnabled');
  /// ```
  Future<void> setBarcodeTypeEnabled(BarcodeType type, bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setBarcodeTypeEnabled', {'type': type.index, 'enabled': enabled});
  }

  /// Retrieves the length range of a specific barcode type.
  ///
  /// [type]: The BarcodeType to retrieve the length range for.
  ///
  /// Returns a [Future] that completes with a List<int> representing the minimum and maximum length of the specified barcode type.
  ///
  /// Example usage:
  /// ```dart
  /// BarcodeType type = BarcodeType.code128;
  /// List<int> lengthRange = await _barkoder.getBarcodeTypeLengthRange(type);
  /// print('Length range of barcode type $type: $lengthRange');
  /// ```
  Future<List<int>> getBarcodeTypeLengthRange(BarcodeType type) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getBarcodeTypeLengthRange', type.index)
        .then((value) {
      return List.from(value);
    });
  }

  /// Sets the length range for the specified barcode type.
  ///
  /// [type]: The BarcodeType to set the length range for.
  /// [min]: The minimum length for the barcode type.
  /// [max]: The maximum length for the barcode type.
  ///
  /// Example usage:
  /// ```dart
  /// BarcodeType type = BarcodeType.code128;
  /// int minLength = 6;
  /// int maxLength = 20;
  /// await _barkoder.setBarcodeTypeLengthRange(type, minLength, maxLength);
  /// print('Length range set for barcode type $type: min=$minLength, max=$maxLength');
  /// ```
  Future<void> setBarcodeTypeLengthRange(BarcodeType type, int min, int max) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setBarcodeTypeLengthRange',
        {'type': type.index, 'min': min, 'max': max});
  }

  /// Retrieves the MSI checksum type.
  ///
  /// Returns a [Future] that completes with a MsiChecksumType enum value representing the checksum type used for MSI barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// MsiChecksumType checksumType = await _barkoder.getMsiChecksumType;
  /// print('MSI checksum type: $checksumType');
  /// ```
  Future<MsiChecksumType> get getMsiChecksumType async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getMsiChecksumType')
        .then((index) {
      return MsiChecksumType.values[index];
    });
  }

  /// Sets the MSI checksum type.
  ///
  /// [checksumType]: The MsiChecksumType to set.
  ///
  /// Example usage:
  /// ```dart
  /// MsiChecksumType checksumType = MsiChecksumType.mod10;
  /// await _barkoder.setMsiChecksumType(checksumType);
  /// print('MSI checksum type set to: $checksumType');
  /// ```
  Future<void> setMsiChecksumType(MsiChecksumType checksumType) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setMsiChecksumType', checksumType.index);
  }

  /// Retrieves the checksum type for Code 39 barcodes.
  ///
  /// Returns a [Future] that completes with a Code39ChecksumType enum value representing the checksum type used for Code39 barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// Code39ChecksumType checksumType = await _barkoder.getCode39ChecksumType;
  /// print('Code39 checksum type: $checksumType');
  /// ```
  Future<Code39ChecksumType> get getCode39ChecksumType async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getCode39ChecksumType')
        .then((index) {
      return Code39ChecksumType.values[index];
    });
  }

  /// Sets the Code39 checksum type.
  ///
  /// [checksumType]: The Code39ChecksumType to set.
  ///
  /// Example usage:
  /// ```dart
  /// Code39ChecksumType checksumType = Code39ChecksumType.enabled;
  /// _barkoder.setCode39ChecksumType(checksumType);
  /// print('Code39 checksum type set to: $checksumType');
  /// ```
  Future<void> setCode39ChecksumType(Code39ChecksumType checksumType) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setCode39ChecksumType', checksumType.index);
  }

  /// Retrieves the Code11 checksum type.
  ///
  /// Returns a [Future] that completes with a Code11ChecksumType enum value representing the checksum type used for Code11 barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// Code11ChecksumType checksumType = await _barkoder.getCode11ChecksumType;
  /// print('Code11 checksum type: $checksumType');
  /// ```
  Future<Code11ChecksumType> get getCode11ChecksumType async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('getCode11ChecksumType')
        .then((index) {
      return Code11ChecksumType.values[index];
    });
  }

  /// Sets the Code11 checksum type.
  ///
  /// [checksumType]: The Code11ChecksumType to set.
  ///
  /// Example usage:
  /// ```dart
  /// Code11ChecksumType checksumType = Code11ChecksumType.single;
  /// await _barkoder.setCode11ChecksumType(checksumType);
  /// print('Code11 checksum type set to: $checksumType');
  /// ```
  Future<void> setCode11ChecksumType(Code11ChecksumType checksumType) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setCode11ChecksumType', checksumType.index);
  }

  /// Retrieves the character set used for encoding barcode data.
  ///
  /// Returns a [Future] that completes with a String representing the encoding character set.
  ///
  /// Example usage:
  /// ```dart
  /// String characterSet = await _barkoder.getEncodingCharacterSet;
  /// print('Encoding character set: $characterSet');
  /// ```
  Future<String> get getEncodingCharacterSet async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getEncodingCharacterSet');
  }

  /// Sets the encoding character set for barcode scanning.
  ///
  /// [characterSet]: The encoding character set to set.
  ///
  /// Example usage:
  /// ```dart
  /// String characterSet = 'utf-8';
  /// _barkoder.setEncodingCharacterSet(characterSet);
  /// print('Encoding character set set to: $characterSet');
  /// ```
  Future<void> setEncodingCharacterSet(String characterSet) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setEncodingCharacterSet', characterSet);
  }

  /// Defines the string match filter applied to decoded results.
  ///
  /// Results expose their match status through `isMatched`.
  ///
  /// [matchFilter]: The match filter string to apply.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setMatchFilter('ABC');
  /// ```
  Future<void> setMatchFilter(String matchFilter) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setMatchFilter', matchFilter);
  }

  /// Retrieves the string match filter applied to decoded results.
  ///
  /// Example usage:
  /// ```dart
  /// String matchFilter = await _barkoder.getMatchFilter();
  /// print('Match filter: $matchFilter');
  /// ```
  Future<String> getMatchFilter() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMatchFilter');
  }

  /// Controls whether only results matching `matchFilter` are returned.
  ///
  /// If `false`, all decoded results are returned, including unmatched results.
  ///
  /// This option only applies when a match filter is active.
  ///
  /// [value]: Whether only matched results are returned.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setReturnOnlyMatchedResults(true);
  /// ```
  Future<void> setReturnOnlyMatchedResults(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setReturnOnlyMatchedResults', value);
  }

  /// Retrieves whether only results matching `matchFilter` are returned.
  ///
  /// Example usage:
  /// ```dart
  /// bool onlyMatched = await _barkoder.getReturnOnlyMatchedResults();
  /// print('Return only matched results: $onlyMatched');
  /// ```
  Future<bool> getReturnOnlyMatchedResults() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getReturnOnlyMatchedResults');
  }

  /// Retrieves the current decoding speed setting for barcode scanning.
  ///
  /// Returns a [Future] that completes with a DecodingSpeed enum value representing the decoding speed.
  ///
  /// Example usage:
  /// ```dart
  /// DecodingSpeed speed = await _barkoder.getDecodingSpeed;
  /// print('Decoding speed: $speed');
  /// ```
  Future<DecodingSpeed> get getDecodingSpeed async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDecodingSpeed').then((index) {
      return DecodingSpeed.values[index];
    });
  }

  /// Sets the decoding speed for barcode scanning.
  ///
  /// [decodingSpeed]: The DecodingSpeed to set.
  ///
  /// Example usage:
  /// ```dart
  /// DecodingSpeed speed = DecodingSpeed.fast;
  /// _barkoder.setDecodingSpeed(speed);
  /// print('Decoding speed set to: $speed');
  /// ```
  Future<void> setDecodingSpeed(DecodingSpeed decodingSpeed) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDecodingSpeed', decodingSpeed.index);
  }

  /// Retrieves the formatting type used for presenting decoded barcode data.
  ///
  /// Returns a [Future] that completes with a FormattingType enum value representing the formatting type.
  ///
  /// Example usage:
  /// ```dart
  /// FormattingType type = await _barkoder.getFormattingType;
  /// print('Formatting type: $type');
  /// ```
  Future<FormattingType> get getFormattingType async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getFormattingType').then((index) {
      return FormattingType.values[index];
    });
  }

  /// Sets the formatting type for barcode scanning.
  ///
  /// [formattingType]: The FormattingType to set.
  ///
  /// Example usage:
  /// ```dart
  /// FormattingType type = FormattingType.gs1;
  /// _barkoder.setFormattingType(type);
  /// print('Formatting type set to: $type');
  /// ```
  Future<void> setFormattingType(FormattingType formattingType) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setFormattingType', formattingType.index);
  }

  /// Retrieves the version of the Barkoder SDK.
  ///
  /// Returns a [Future] that completes with a String representing the version of the Barkoder SDK.
  ///
  /// Example usage:
  /// ```dart
  /// String version = await _barkoder.getVersion;
  /// print('Barkoder SDK version: $version');
  /// ```
  Future<String> get getVersion async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getVersion');
  }

  /// Retrieves the version of the Barkoder library.
  ///
  /// Returns a [Future] that completes with a String representing the version of the Barkoder library.
  ///
  /// Example usage:
  /// ```dart
  /// String libVersion = await _barkoder.getLibVersion;
  /// print('Barkoder library version: $libVersion');
  /// ```
  Future<String> get getLibVersion async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getLibVersion');
  }

  /// Retrieves the value indicating whether deblurring is enabled for UPC/EAN barcodes.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether UPC/EAN deblur is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isUpcEanDeblurEnabled;
  /// print('UPC/EAN deblur enabled: $isEnabled');
  /// ```
  Future<bool> get isUpcEanDeblurEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isUpcEanDeblurEnabled');
  }

  /// Sets whether the deblurring feature for UPC/EAN barcodes is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable UPC/EAN deblur.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// await _barkoder.setUpcEanDeblurEnabled(isEnabled);
  /// print('UPC/EAN deblur enabled set to: $isEnabled');
  /// ```
  Future<void> setUpcEanDeblurEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setUpcEanDeblurEnabled', enabled);
  }

  /// Sets the maximum number of results to be returned from barcode scanning.
  ///
  /// [maximumResultsCount]: The maximum number of results to be returned.
  ///
  /// Example usage:
  /// ```dart
  /// int maxResults = 10;
  /// await _barkoder.setMaximumResultsCount(maxResults);
  /// print('Maximum results count set to: $maxResults');
  /// ```
  Future<void> setMaximumResultsCount(int maximumResultsCount) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setMaximumResultsCount', maximumResultsCount);
  }

  /// Retrieves the maximum number of results to be returned from barcode scanning at once.
  ///
  /// Returns a [Future] that completes with a double representing the maximum number of results to be returned.
  ///
  /// Example usage:
  /// ```dart
  /// double maxResults = await _barkoder.getMaximumResultsCount;
  /// print('Maximum results count: $maxResults');
  /// ```
  Future<double> get getMaximumResultsCount async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMaximumResultsCount');
  }

  /// Checks if the detection of misshaped 1D barcodes is enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether misshaped 1D barcodes are enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isMisshaped1DEnabled;
  /// print('Misshaped 1D barcodes enabled: $isEnabled');
  /// ```
  Future<bool> get isMisshaped1DEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isMisshaped1DEnabled');
  }

  /// Sets whether the detection of misshaped 1D barcodes is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable misshaped 1D barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setMisshaped1DEnabled(isEnabled);
  /// print('Misshaped 1D barcodes enabled set to: $isEnabled');
  /// ```
  Future<void> setMisshaped1DEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setMisshaped1DEnabled', enabled);
  }

  /// Sets whether Vehicle Identification Number (VIN) restrictions are enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable VIN restrictions.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setEnableVINRestrictions(isEnabled);
  /// print('VIN restrictions enabled set to: $isEnabled');
  /// ```
  Future<void> setEnableVINRestrictions(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setEnableVINRestrictions', enabled);
  }

  /// Checks if VIN restrictions are enabled.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether VIN restrictions are enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isVINRestrictionsEnabled;
  /// print('VIN restrictions enabled: $isEnabled');
  /// ```
  Future<bool> get isVINRestrictionsEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isVINRestrictionsEnabled');
  }

  /// Retrieves whether Direct Part Marking (DPM) mode for Datamatrix barcodes is enabled
  ///
  /// Returns a [Future] that completes with a boolean indicating whether Direct Part Marking (DPM) mode for Datamatrix barcodes is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isDatamatrixDpmModeEnabled;
  /// print('DPM mode for Datamatrix barcodes enabled: $isEnabled');
  /// ```
  Future<bool> get isDatamatrixDpmModeEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isDatamatrixDpmModeEnabled');
  }

  /// Sets whether the Direct Part Marking (DPM) mode for Datamatrix barcodes is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable DPM mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setDatamatrixDpmModeEnabled(isEnabled);
  /// print('Datamatrix DPM mode enabled set to: $isEnabled');
  /// ```
  Future<void> setDatamatrixDpmModeEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDatamatrixDpmModeEnabled', enabled);
  }

  /// Retrieves whether Direct Part Marking (DPM) mode for QR barcodes is enabled
  ///
  /// Returns a [Future] that completes with a boolean indicating whether Direct Part Marking (DPM) mode for QR barcodes is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isQrDpmModeEnabled;
  /// print('DPM mode for QR barcodes enabled: $isEnabled');
  /// ```
  Future<bool> get isQrDpmModeEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isQrDpmModeEnabled');
  }

  /// Sets whether the Direct Part Marking (DPM) mode for QR barcodes is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable DPM mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setQrDpmModeEnabled(isEnabled);
  /// print('QR DPM mode enabled set to: $isEnabled');
  /// ```
  Future<void> setQrDpmModeEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrDpmModeEnabled', enabled);
  }

  /// Retrieves whether the QR multi-part merge mode is enabled
  ///
  /// Returns a [Future] that completes with a boolean indicating whether the QR multi-part merge mode is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isQrMultiPartMergeEnabled;
  /// print('QR multi-part merge mode enabled: $isEnabled');
  /// ```
  Future<bool> get isQrMultiPartMergeEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isQrMultiPartMergeEnabled');
  }

  /// Sets whether the QR multi-part merge mode is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable multi-part merge mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setQrMultiPartMergeEnabled(isEnabled);
  /// print('QR multi-part merge mode enabled set to: $isEnabled');
  /// ```
  Future<void> setQrMultiPartMergeEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrMultiPartMergeEnabled', enabled);
  }

  /// Retrieves whether Direct Part Marking (DPM) mode for QR Micro barcodes is enabled
  ///
  /// Returns a [Future] that completes with a boolean indicating whether Direct Part Marking (DPM) mode for QR Micro barcodes is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isQrMicroDpmModeEnabled;
  /// print('DPM mode for QR Micro barcodes enabled: $isEnabled');
  /// ```
  Future<bool> get isQrMicroDpmModeEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isQrMicroDpmModeEnabled');
  }

  /// Sets whether the Direct Part Marking (DPM) mode for QR Micro barcodes is enabled.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable DPM mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setQrMicroDpmModeEnabled(isEnabled);
  /// print('QR Micro DPM mode enabled set to: $isEnabled');
  /// ```
  Future<void> setQrMicroDpmModeEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrMicroDpmModeEnabled', enabled);
  }

  /// Sets whether the detection of misshaped 1D barcodes is enabled.
  ///
  /// Deprecated: use [setMisshaped1DEnabled], which does the same thing.
  @Deprecated('Use setMisshaped1DEnabled instead.')
  Future<void> setEnableMisshaped1DEnabled(bool enabled) {
    return setMisshaped1DEnabled(enabled);
  }

  /// Configures the Barkoder functionality based on the provided configuration.
  ///
  /// [barkoderConfig]: The BarkoderConfig object containing the configuration settings.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderConfig config = BarkoderConfig(
  ///   pinchToZoomEnabled: true,
  ///   beepOnSuccessEnabled: true,
  ///   // Add other configuration settings here
  /// );
  /// _barkoder.configureBarkoder(config);
  /// print('Barkoder configured successfully.');
  /// ```
  Future<void> configureBarkoder(BarkoderConfig barkoderConfig) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'configureBarkoder', jsonEncode(barkoderConfig));
  }

  /// Retrieves whether Master checksum is enabled when scanning ID Documents
  ///
  /// Returns a [Future] that completes with a boolean indicating whether Master checksum is enabled when scanning ID Documents.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = await _barkoder.isIdDocumentMasterChecksumEnabled;
  /// print('ID Documents master checksum is required(enabled): $isEnabled');
  /// ```
  Future<bool> get isIdDocumentMasterChecksumEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('isIdDocumentMasterChecksumEnabled');
  }

  /// Sets whether Master checksum should be required when scanning ID Documents.
  ///
  /// [enabled]: A boolean indicating whether to enable or disable Master checksum.
  ///
  /// Example usage:
  /// ```dart
  /// bool isEnabled = true;
  /// _barkoder.setIdDocumentMasterChecksumEnabled(isEnabled);
  /// print('Master checksum enabled set to: $isEnabled');
  /// ```
  Future<void> setIdDocumentMasterChecksumEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setIdDocumentMasterChecksumEnabled', enabled);
  }

  /// Sets whether the UPC-E barcodes should be expanded to UPC-A format.
  ///
  /// [enabled]: A boolean indicating whether to enable the expansion for UPC-E barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// bool expandToUPCA = true;
  /// _barkoder.setUPCEexpandToUPCA(expandToUPCA);
  /// print('UPC-E expansion to UPC-A enabled: $expandToUPCA');
  /// ```
  Future<void> setUPCEexpandToUPCA(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setUPCEexpandToUPCA', enabled);
  }

  /// Sets whether the UPC-E1 barcodes should be expanded to UPC-A format.
  ///
  /// [enabled]: A boolean indicating whether to enable the expansion for UPC-E1 barcodes.
  ///
  /// Example usage:
  /// ```dart
  /// bool expandToUPCA = true;
  /// _barkoder.setUPCE1expandToUPCA(expandToUPCA);
  /// print('UPC-E1 expansion to UPC-A enabled: $expandToUPCA');
  /// ```
  Future<void> setUPCE1expandToUPCA(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setUPCE1expandToUPCA', enabled);
  }

  /// Setting a custom option.
  ///
  /// [string]: A string value.
  /// [int]: An integer value.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setCustomOption('optionKey', 1);
  /// print('Custom option set.');
  /// ```
  Future<void> setCustomOption(String option, int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel
        .invokeMethod('setCustomOption', {'option': option, 'value': value});
  }

  /// Retrieves the hexadecimal color code representing the line color of the scanning indicator on the camera preview.
  ///
  /// Example usage:
  /// ```dart
  /// String indicatorColor = await _barkoder.getScanningIndicatorColorHex();
  /// print('Scanning indicator color: $indicatorColor');
  /// ```
  Future<String> get getScanningIndicatorColorHex async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getScanningIndicatorColorHex');
  }

  /// Sets the color of the lines outlining the scanning indicator for barcode scanning on the camera feed.
  ///
  /// [hexColor]: The hexadecimal representation of the color.
  ///
  /// Example usage:
  /// ```dart
  /// String indicatorColor = '#FF0000'; // Red color
  /// _barkoder.setScanningIndicatorColor(indicatorColor);
  /// print('Scanning indicator color set to: $indicatorColor');
  /// ```
  Future<void> setScanningIndicatorColor(String hexColor) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod(
        'setScanningIndicatorColor', hexColor);
  }

  /// Retrieves the current width setting for the scanning indicator on the camera preview.
  ///
  /// Example usage:
  /// ```dart
  /// double indicatorWidth = await _barkoder.getScanningIndicatorWidth();
  /// print('Scanning indicator width: $indicatorWidth');
  /// ```
  Future<double> get getScanningIndicatorWidth async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getScanningIndicatorWidth');
  }

  /// Sets the width of the scanning indicator for barcode scanning on the camera feed.
  ///
  /// [lineWidth]: The width of the scanning indicator to set.
  ///
  /// Example usage:
  /// ```dart
  /// double indicatorWidth = 3.0;
  /// _barkoder.setScanningIndicatorWidth(indicatorWidth);
  /// print('Scanning indicator width set to: $indicatorWidth');
  /// ```
  Future<void> setScanningIndicatorWidth(double lineWidth) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setScanningIndicatorWidth', lineWidth);
  }

  /// Retrieves the current animation setting for the scanning indicator on the camera preview.
  ///
  /// Example usage:
  /// ```dart
  /// int animation = await _barkoder.getScanningIndicatorAnimation();
  /// print('Scanning indicator animation: $animation');
  /// ```
  Future<int> get getScanningIndicatorAnimation async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getScanningIndicatorAnimation');
  }

  /// Sets the animation of the scanning indicator for barcode scanning on the camera feed.
  ///
  /// [animation]: The animation of the scanning indicator to set.
  ///
  /// Example usage:
  /// ```dart
  /// int animation = 1;
  /// _barkoder.setScanningIndicatorAnimation(animation);
  /// print('Scanning indicator animation set to: $animation');
  /// ```
  Future<void> setScanningIndicatorAnimation(int animation) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setScanningIndicatorAnimation', animation);
  }

  /// Retrieves if the scanning indicator is set to be always visible on the camera preview.
  ///
  /// Example usage:
  /// ```dart
  /// bool alwaysVisible = await _barkoder.isScanningIndicatorAlwaysVisible;
  /// print('Scanning indicator always visible: $alwaysVisible');
  /// ```
  Future<bool> get isScanningIndicatorAlwaysVisible async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('isScanningIndicatorAlwaysVisible');
  }

  /// Sets the scanning indicator to be always shown on the camera feed.
  ///
  /// [value]: A boolean indicating whether the scanning indicator should always remain visible.
  ///
  /// Example usage:
  /// ```dart
  /// bool alwaysVisible = true;
  /// _barkoder.setScanningIndicatorAlwaysVisible(alwaysVisible);
  /// print('Scanning indicator always visible: $alwaysVisible');
  /// ```
  Future<void> setScanningIndicatorAlwaysVisible(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setScanningIndicatorAlwaysVisible', value);
  }

  /// Sets the camera's exposure dynamically based on the provided intensity, cycling through predefined compensation values.
  ///
  /// [value]: The integer value for the exposure intensity.
  ///
  /// Example usage:
  /// ```dart
  /// int dynamicExposure = 4;
  /// _barkoder.setDynamicExposure(dynamicExposure);
  /// print('Camera dynamic exposure: $dynamicExposure');
  /// ```
  Future<void> setDynamicExposure(int dynamicExposure) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setDynamicExposure', dynamicExposure);
  }

  /// Sets the camera's exposure by cycling through the supplied exposure compensation values.
  ///
  /// [values]: The exposure compensation offsets, such as [-1, 0, 1]. An empty list stops cycling and resets compensation to zero.
  ///
  /// Example usage:
  /// ```dart
  /// List<double> values = [-1, 0, 1];
  /// _barkoder.setExposureCompensationSequence(values);
  /// print('Camera exposure compensation sequence: $values');
  /// ```
  Future<void> setExposureCompensationSequence(List<double> values) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setExposureCompensationSequence', values);
  }

  /// Sets the camera to use the center of the viewfinder for focus and exposure.
  ///
  /// [value]: A boolean indicating whether the center of the viewfinder should be used.
  ///
  /// Example usage:
  /// ```dart
  /// bool value = true;
  /// _barkoder.setCentricFocusAndExposure(value);
  /// print('Centric focus and exposure: $value');
  /// ```
  Future<void> setCentricFocusAndExposure(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setCentricFocusAndExposure', value);
  }

  /// Sets wheter Composite Mode should be enabled when scanning.
  ///
  /// [value]: The integer value if composite mode should be enabled.
  ///
  /// Example usage:
  /// ```dart
  /// int value = 1;
  /// _barkoder.setEnableComposite(value);
  /// print('Enable composite: $value');
  /// ```
  Future<void> setEnableComposite(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setEnableComposite', value);
  }

  /// Enable or disable video stabilization for smoother video capture.
  ///
  /// [value]: A boolean indicating whether video stabilization should be enabled/disabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool value = true;
  /// _barkoder.setVideoStabilization(value);
  /// print('Video stabilization: $value');
  /// ```
  Future<void> setVideoStabilization(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setVideoStabilization', value);
  }

  /// Sets the camera to be used for scanning (back/front)
  ///
  /// [value]: The value which camera should be used.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderCameraPosition cameraPosition = BarkoderCameraPosition.BACK;
  /// _barkoder.setCamera(cameraPosition);
  /// print('Barkoder camera position set to: $cameraPosition');
  /// ```
  Future<void> setCamera(BarkoderCameraPosition value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setCamera', value.index);
  }

  /// Enables or disables showing duplicate barcode locations on the preview overlay.
  ///
  /// [value]: A boolean indicating whether to show duplicate barcode locations.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setShowDuplicatesLocations(true);
  /// ```
  Future<void> setShowDuplicatesLocations(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setShowDuplicatesLocations', value);
  }

  /// Sets the AR mode used for barcode scanning visualization.
  ///
  /// [value]: The AR mode to set.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARMode(BarkoderARMode.interactive);
  /// ```
  Future<void> setARMode(BarkoderARMode value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARMode', value.index);
  }

  /// Sets the delay (in milliseconds) after which a detected AR result is considered expired and removed.
  ///
  /// [value]: Delay duration in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARResultDisappearanceDelayMs(800);
  /// ```
  Future<void> setARResultDisappearanceDelayMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARResultDisappearanceDelayMs', value);
  }

  /// Sets the speed at which barcode location overlays transition positions.
  ///
  /// [value]: The speed value.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARLocationTransitionSpeed(0.3);
  /// ```
  Future<void> setARLocationTransitionSpeed(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARLocationTransitionSpeed', value);
  }

  /// Sets the refresh mode for the AR overlay on the camera preview.
  ///
  /// [value]: The AR overlay refresh mode to set.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setAROverlayRefresh(BarkoderAROverlayRefresh.smooth);
  /// ```
  Future<void> setAROverlayRefresh(BarkoderAROverlayRefresh value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setAROverlayRefresh', value.index);
  }

  /// Sets the color used for drawing the overlay around selected barcodes in AR mode.
  ///
  /// [value]: The color in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARSelectedLocationColor('#00FF00');
  /// ```
  Future<void> setARSelectedLocationColor(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARSelectedLocationColor', value);
  }

  /// Sets the color used for drawing the overlay around non-selected barcodes in AR mode.
  ///
  /// [value]: The color in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARNonSelectedLocationColor('#FF0000');
  /// ```
  Future<void> setARNonSelectedLocationColor(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARNonSelectedLocationColor', value);
  }

  /// Sets the line width of the overlay for selected barcodes in AR mode.
  ///
  /// [value]: The width to set.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARSelectedLocationLineWidth(2.0);
  /// ```
  Future<void> setARSelectedLocationLineWidth(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARSelectedLocationLineWidth', value);
  }

  /// Sets the line width of the overlay for non-selected barcodes in AR mode.
  ///
  /// [value]: The width to set.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARNonSelectedLocationLineWidth(1.0);
  /// ```
  Future<void> setARNonSelectedLocationLineWidth(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARNonSelectedLocationLineWidth', value);
  }

  /// Sets the style of location overlays drawn around detected barcodes.
  ///
  /// [value]: The location type style to use.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARLocationType(BarkoderARLocationType.tight);
  /// ```
  Future<void> setARLocationType(BarkoderARLocationType value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARLocationType', value.index);
  }

  /// Enables or disables the ability to freeze/unfreeze scanning via double-tap gesture in AR mode.
  ///
  /// [enabled]: Whether to enable the double-tap freeze feature.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARDoubleTapToFreezeEnabled(true);
  /// ```
  Future<void> setARDoubleTapToFreezeEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARDoubleTapToFreezeEnabled', enabled);
  }

  /// Enables or disables the capturing and processing of image data when a barcode is selected for AR mode.
  ///
  /// [enabled]: A boolean indicating whether to enable image result.
  ///
  /// Example usage:
  /// ```dart
  /// bool arImageResultEnabled = true;
  /// _barkoder.setARImageResultEnabled(arImageResultEnabled);
  /// print('AR Image result enabled: $arImageResultEnabled');
  /// ```
  Future<void> setARImageResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARImageResultEnabled', enabled);
  }

  /// Enables or disables the barcode thumbnail on result for AR mode.
  ///
  /// [enabled]: A boolean indicating whether to enable barcode thumbnail on result.
  ///
  /// Example usage:
  /// ```dart
  /// bool arThumbnailEnabled = true;
  /// _barkoder.setARBarcodeThumbnailOnResultEnabled(arThumbnailEnabled);
  /// print('AR Barcode thumbnail on result enabled: $arThumbnailEnabled');
  /// ```
  Future<void> setARBarcodeThumbnailOnResultEnabled(bool enabled) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setARBarcodeThumbnailOnResultEnabled', enabled);
  }

  /// Sets the maximum number of results allowed in a single AR scanning session.
  ///
  /// [value]: The maximum number of results.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARResultLimit(5);
  /// ```
  Future<void> setARResultLimit(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARResultLimit', value);
  }

  /// Sets whether scanning continues when the result limit is reached (only in `.interactiveDisabled` mode).
  ///
  /// [value]: A boolean indicating whether to continue scanning.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARContinueScanningOnLimit(true);
  /// ```
  Future<void> setARContinueScanningOnLimit(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARContinueScanningOnLimit', value);
  }

  /// Sets whether results are emitted only at AR session end (or when the limit is reached).
  ///
  /// [value]: A boolean indicating whether results are emitted only at the end of the session.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setAREmitResultsAtSessionEndOnly(true);
  /// ```
  Future<void> setAREmitResultsAtSessionEndOnly(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setAREmitResultsAtSessionEndOnly', value);
  }

  /// When AR mode is `matchFilter`, controls whether only matched results are returned.
  ///
  /// If `false`, all detected results are returned, while unmatched results remain marked through `isMatched`.
  ///
  /// This option only applies when `arMode == matchFilter` and a match filter is active.
  ///
  /// [value]: Whether only matched AR results are returned.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARReturnOnlyMatchedResults(true);
  /// ```
  Future<void> setARReturnOnlyMatchedResults(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARReturnOnlyMatchedResults', value);
  }

  /// When AR mode is `matchFilter`, controls whether only matched results are displayed.
  ///
  /// If `false`, all decoded results are displayed, including unmatched results.
  ///
  /// This option only applies when `arMode == matchFilter` and a match filter is active.
  ///
  /// [value]: Whether only matched AR results are displayed.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARDisplayOnlyMatchedResults(true);
  /// ```
  Future<void> setARDisplayOnlyMatchedResults(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARDisplayOnlyMatchedResults', value);
  }

  /// Sets the height of the header text label shown above the barcode in AR mode.
  ///
  /// [value]: Header height.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderHeight(24.0);
  /// ```
  Future<void> setARHeaderHeight(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderHeight', value);
  }

  /// Sets the condition under which the header text is shown above the barcode.
  ///
  /// [value]: The display mode for the AR header.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderShowMode(BarkoderARHeaderShowMode.onSelected);
  /// ```
  Future<void> setARHeaderShowMode(BarkoderARHeaderShowMode value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderShowMode', value.index);
  }

  /// Sets the maximum text height used for rendering AR header text.
  ///
  /// [value]: Maximum height.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderMaxTextHeight(22.0);
  /// ```
  Future<void> setARHeaderMaxTextHeight(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderMaxTextHeight', value);
  }

  /// Sets the minimum text height used for rendering AR header text.
  ///
  /// [value]: Minimum height.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderMinTextHeight(12.0);
  /// ```
  Future<void> setARHeaderMinTextHeight(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderMinTextHeight', value);
  }

  /// Sets the text color of the header when the barcode is in a selected state.
  ///
  /// [value]: The color in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderTextColorSelected('#FFFFFF');
  /// ```
  Future<void> setARHeaderTextColorSelected(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderTextColorSelected', value);
  }

  /// Sets the text color of the header when the barcode is not selected.
  ///
  /// [value]: The color in hexadecimal format.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderTextColorNonSelected('#AAAAAA');
  /// ```
  Future<void> setARHeaderTextColorNonSelected(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderTextColorNonSelected', value);
  }

  /// Sets the horizontal margin applied to the header text in AR mode, creating equal padding on both sides.
  ///
  /// [value]: Horizontal margin.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderHorizontalTextMargin(8.0);
  /// ```
  Future<void> setARHeaderHorizontalTextMargin(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderHorizontalTextMargin', value);
  }

  /// Sets the vertical margin applied to the header text in AR mode, creating equal padding on both sides.
  ///
  /// [value]: Vetical margin.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderVerticalTextMargin(4.0);
  /// ```
  Future<void> setARHeaderVerticalTextMargin(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderVerticalTextMargin', value);
  }

  /// Sets the format string for the AR header text above each barcode.
  ///
  /// [value]: Format string with placeholders (e.g., `[barcode_text]`).
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.setARHeaderTextFormat('[barcode_text] - [barcode_type]');
  /// ```
  Future<void> setARHeaderTextFormat(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('setARHeaderTextFormat', value);
  }

  /// Configures the close button displayed during scanning.
  /// All color strings are hex (e.g., "#3472c9"), and icon strings are Base64.
  ///
  /// [visible]: Show the button while scanning.
  /// [positionX]: X position in points.
  /// [positionY]: Y position in points.
  /// [iconSize]: Glyph point size.
  /// [tintColor]: Icon tint as a hex string; leave "" to use the default.
  /// [backgroundColor]: Button background as a hex string; leave "" for default (clear).
  /// [cornerRadius]: Corner radius.
  /// [padding]: Inner padding around the glyph.
  /// [useCustomIcon]: Set true to use the provided custom icon.
  /// [customIcon]: Custom icon as a Base64-encoded image string.
  ///
  Future<void> configureCloseButton({
    required bool visible,
    required double positionX,
    required double positionY,
    required double iconSize,
    required String tintColor,
    required String backgroundColor,
    required double cornerRadius,
    required double padding,
    required bool useCustomIcon,
    required String customIcon, // base64 string
  }) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('configureCloseButton', {
      'visible': visible,
      'positionX': positionX,
      'positionY': positionY,
      'iconSize': iconSize,
      'tintColor': tintColor,
      'backgroundColor': backgroundColor,
      'cornerRadius': cornerRadius,
      'padding': padding,
      'useCustomIcon': useCustomIcon,
      'customIcon': customIcon,
    });
  }

  /// Configures the flash (torch) button displayed during scanning; auto-hides if the device torch is unavailable.
  /// All color strings are hex (e.g., "#3472c9"), and icon strings are Base64.
  ///
  /// [visible]: Show the button while scanning.
  /// [positionX]: X position in points.
  /// [positionY]: Y position in points.
  /// [iconSize]: Glyph point size.
  /// [tintColor]: Icon tint as a hex string; leave "" to use the default.
  /// [backgroundColor]: Button background as a hex string; leave "" for default (clear).
  /// [cornerRadius]: Corner radius.
  /// [padding]: Inner padding around the glyph.
  /// [useCustomIcon]: Set true to use the provided custom icons.
  /// [customIconFlashOn]: ON-state icon as a Base64-encoded image string.
  /// [customIconFlashOff]: OFF-state icon as a Base64-encoded image string.
  ///
  Future<void> configureFlashButton({
    required bool visible,
    required double positionX,
    required double positionY,
    required double iconSize,
    required String tintColor,
    required String backgroundColor,
    required double cornerRadius,
    required double padding,
    required bool useCustomIcon,
    required String customIconFlashOn,  // base64
    required String customIconFlashOff, // base64
  }) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('configureFlashButton', {
      'visible': visible,
      'positionX': positionX,
      'positionY': positionY,
      'iconSize': iconSize,
      'tintColor': tintColor,
      'backgroundColor': backgroundColor,
      'cornerRadius': cornerRadius,
      'padding': padding,
      'useCustomIcon': useCustomIcon,
      'customIconFlashOn': customIconFlashOn,
      'customIconFlashOff': customIconFlashOff,
    });
  }

  /// Configures the zoom button displayed during scanning.
  /// All color strings are hex (e.g., "#3472c9"), and icon strings are Base64.
  ///
  /// [visible]: Show the button while scanning.
  /// [positionX]: X position in points.
  /// [positionY]: Y position in points.
  /// [iconSize]: Glyph point size.
  /// [tintColor]: Icon tint as a hex string; leave "" to use the default.
  /// [backgroundColor]: Button background as a hex string; leave "" for default (clear).
  /// [cornerRadius]: Corner radius.
  /// [padding]: Inner padding around the glyph.
  /// [useCustomIcon]: Set true to use the provided custom icons.
  /// [customIconZoomedIn]: Zoomed-in state icon as a Base64-encoded image string.
  /// [customIconZoomedOut]: Zoomed-out state icon as a Base64-encoded image string.
  /// [zoomedInFactor]: Zoom factor to apply when toggled in (e.g., 2.0).
  /// [zoomedOutFactor]: Zoom factor to apply when toggled out (e.g., 1.0).
  ///`
  Future<void> configureZoomButton({
    required bool visible,
    required double positionX,
    required double positionY,
    required double iconSize,
    required String tintColor,
    required String backgroundColor,
    required double cornerRadius,
    required double padding,
    required bool useCustomIcon,
    required String customIconZoomedIn,   // base64
    required String customIconZoomedOut,  // base64
    required double zoomedInFactor,
    required double zoomedOutFactor,
  }) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return _methodChannel.invokeMethod('configureZoomButton', {
      'visible': visible,
      'positionX': positionX,
      'positionY': positionY,
      'iconSize': iconSize,
      'tintColor': tintColor,
      'backgroundColor': backgroundColor,
      'cornerRadius': cornerRadius,
      'padding': padding,
      'useCustomIcon': useCustomIcon,
      'customIconZoomedIn': customIconZoomedIn,
      'customIconZoomedOut': customIconZoomedOut,
      'zoomedInFactor': zoomedInFactor,
      'zoomedOutFactor': zoomedOutFactor,
    });
  }

  /// Selects all barcodes that are currently visible in AR mode..
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.selectVisibleBarcodes();
  /// print('Selected visible barcodes');
  /// ```
  Future<void> selectVisibleBarcodes() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('selectVisibleBarcodes');
  }

  /// Clears the current AR result cache and removes all rendered AR barcode overlays without stopping the camera, ending the scanning session, or emitting results.
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.resetARCache();
  /// print('AR cache reset');
  /// ```
  Future<void> resetARCache() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('resetARCache');
  }

  /// Retrieves whether showing duplicate barcode locations in the AR view is enabled.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool showDuplicates = await _barkoder.getShowDuplicatesLocations();
  /// print('Show duplicates locations: $showDuplicates');
  /// ```
  Future<bool> getShowDuplicatesLocations() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getShowDuplicatesLocations');
  }

    /// Retrieves the current AR mode used for barcode scanning.
  ///
  /// Returns a [Future] that completes with a [BarkoderARMode] value.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderARMode mode = await _barkoder.getARMode();
  /// print('Current AR Mode: $mode');
  /// ```
  Future<BarkoderARMode> getARMode() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final index = await _methodChannel.invokeMethod('getARMode');
    return BarkoderARMode.values[index];
  }

  /// Retrieves the delay after which AR results disappear once detected.
  ///
  /// Returns a [Future] that completes with an [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int delay = await _barkoder.getARResultDisappearanceDelayMs();
  /// print('AR result disappearance delay: $delay ms');
  /// ```
  Future<int> getARResultDisappearanceDelayMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARResultDisappearanceDelayMs');
  }

  /// Retrieves the transition speed for AR barcode location overlays.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double speed = await _barkoder.getARLocationTransitionSpeed();
  /// print('AR transition speed: $speed');
  /// ```
  Future<double> getARLocationTransitionSpeed() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARLocationTransitionSpeed');
  }

  /// Retrieves the AR overlay refresh mode.
  ///
  /// Returns a [Future] that completes with a [BarkoderAROverlayRefresh] enum value.
  ///
  /// Example usage:
  /// ```dart
  /// var mode = await _barkoder.getAROverlayRefresh();
  /// print('AR overlay refresh mode: $mode');
  /// ```
  Future<BarkoderAROverlayRefresh> getAROverlayRefresh() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    final index = await _methodChannel.invokeMethod('getAROverlayRefresh');
    return BarkoderAROverlayRefresh.values[index];
  }

  /// Retrieves the color used for selected barcode overlays in AR mode.
  ///
  /// Returns a [Future] that completes with a [String] hex color.
  ///
  /// Example usage:
  /// ```dart
  /// String color = await _barkoder.getARSelectedLocationColor();
  /// print('Selected location color: $color');
  /// ```
  Future<String> getARSelectedLocationColor() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARSelectedLocationColor');
  }

  /// Retrieves the color used for non-selected barcode overlays in AR mode.
  ///
  /// Returns a [Future] that completes with a [String] hex color.
  ///
  /// Example usage:
  /// ```dart
  /// String color = await _barkoder.getARNonSelectedLocationColor();
  /// print('Non-selected location color: $color');
  /// ```
  Future<String> getARNonSelectedLocationColor() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARNonSelectedLocationColor');
  }

  /// Retrieves the line width for selected barcode overlays in AR mode.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double width = await _barkoder.getARSelectedLocationLineWidth();
  /// print('Selected line width: $width');
  /// ```
  Future<double> getARSelectedLocationLineWidth() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARSelectedLocationLineWidth');
  }

  /// Retrieves the line width for non-selected barcode overlays in AR mode.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double width = await _barkoder.getARNonSelectedLocationLineWidth();
  /// print('Non-selected line width: $width');
  /// ```
  Future<double> getARNonSelectedLocationLineWidth() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARNonSelectedLocationLineWidth');
  }

  /// Retrieves the style of AR location overlays (tight, bounding box, none).
  ///
  /// Returns a [Future] that completes with a [BarkoderARLocationType] value.
  ///
  /// Example usage:
  /// ```dart
  /// var type = await _barkoder.getARLocationType();
  /// print('AR location type: $type');
  /// ```
  Future<BarkoderARLocationType> getARLocationType() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    final index = await _methodChannel.invokeMethod('getARLocationType');
    return BarkoderARLocationType.values[index];
  }

  /// Checks whether double-tap to freeze is enabled in AR mode.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool enabled = await _barkoder.isARDoubleTapToFreezeEnabled();
  /// print('Double tap to freeze: $enabled');
  /// ```
  Future<bool> isARDoubleTapToFreezeEnabled() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('isARDoubleTapToFreezeEnabled');
  }

  /// Retrieves whether image result is enabled for AR mode.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether image result is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool arImageResultEnabled = await _barkoder.isARImageResultEnabled;
  /// print('AR Image result enabled: $arImageResultEnabled');
  /// ```
  Future<bool> get isARImageResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isARImageResultEnabled');
  }

  /// Retrieves whether barcode thumbnail on result is enabled for AR mode.
  ///
  /// Returns a [Future] that completes with a boolean indicating whether barcode thumbnail on result is enabled.
  ///
  /// Example usage:
  /// ```dart
  /// bool arThumbnailEnabled = await _barkoder.isARBarcodeThumbnailOnResultEnabled;
  /// print('AR Barcode thumbnail on result enabled: $arThumbnailEnabled');
  /// ```
  Future<bool> get isARBarcodeThumbnailOnResultEnabled async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel
        .invokeMethod('isARBarcodeThumbnailOnResultEnabled');
  }

  /// Retrieves the maximum number of results allowed in a single AR scanning session.
  ///
  /// Example usage:
  /// ```dart
  /// int resultLimit = await _barkoder.getARResultLimit;
  /// ```
  Future<int> get getARResultLimit async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return await _methodChannel.invokeMethod('getARResultLimit');
  }

  /// Retrieves whether scanning continues when the result limit is reached (only in `.interactiveDisabled` mode).
  ///
  /// Example usage:
  /// ```dart
  /// bool continueScanning = await _barkoder.getARContinueScanningOnLimit;
  /// ```
  Future<bool> get getARContinueScanningOnLimit async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return await _methodChannel.invokeMethod('getARContinueScanningOnLimit');
  }

  /// Retrieves whether results are emitted only at AR session end (or when the limit is reached).
  ///
  /// Example usage:
  /// ```dart
  /// bool emitAtEnd = await _barkoder.getAREmitResultsAtSessionEndOnly;
  /// ```
  Future<bool> get getAREmitResultsAtSessionEndOnly async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return await _methodChannel.invokeMethod('getAREmitResultsAtSessionEndOnly');
  }

  /// Retrieves whether only matched results are returned in AR match filter mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool onlyMatched = await _barkoder.getARReturnOnlyMatchedResults();
  /// print('AR return only matched results: $onlyMatched');
  /// ```
  Future<bool> getARReturnOnlyMatchedResults() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return await _methodChannel.invokeMethod('getARReturnOnlyMatchedResults');
  }

  /// Retrieves whether only matched results are displayed in AR match filter mode.
  ///
  /// Example usage:
  /// ```dart
  /// bool onlyMatched = await _barkoder.getARDisplayOnlyMatchedResults();
  /// print('AR display only matched results: $onlyMatched');
  /// ```
  Future<bool> getARDisplayOnlyMatchedResults() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    return await _methodChannel.invokeMethod('getARDisplayOnlyMatchedResults');
  }

  /// Retrieves the header height above barcode in AR mode.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double height = await _barkoder.getARHeaderHeight();
  /// print('AR header height: $height');
  /// ```
  Future<double> getARHeaderHeight() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderHeight');
  }

  /// Retrieves the header display mode (always, on selected, never).
  ///
  /// Returns a [Future] that completes with a [BarkoderARHeaderShowMode] value.
  ///
  /// Example usage:
  /// ```dart
  /// var mode = await _barkoder.getARHeaderShowMode();
  /// print('AR header show mode: $mode');
  /// ```
  Future<BarkoderARHeaderShowMode> getARHeaderShowMode() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    final index = await _methodChannel.invokeMethod('getARHeaderShowMode');
    return BarkoderARHeaderShowMode.values[index];
  }

  /// Retrieves the maximum text height for AR headers.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double maxHeight = await _barkoder.getARHeaderMaxTextHeight();
  /// print('Max text height: $maxHeight');
  /// ```
  Future<double> getARHeaderMaxTextHeight() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderMaxTextHeight');
  }

  /// Retrieves the minimum text height for AR headers.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double minHeight = await _barkoder.getARHeaderMinTextHeight();
  /// print('Min text height: $minHeight');
  /// ```
  Future<double> getARHeaderMinTextHeight() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderMinTextHeight');
  }

  /// Retrieves the header text color for selected barcodes.
  ///
  /// Returns a [Future] that completes with a [String] hex color.
  ///
  /// Example usage:
  /// ```dart
  /// String color = await _barkoder.getARHeaderTextColorSelected();
  /// print('Header selected text color: $color');
  /// ```
  Future<String> getARHeaderTextColorSelected() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderTextColorSelected');
  }

  /// Retrieves the header text color for non-selected barcodes.
  ///
  /// Returns a [Future] that completes with a [String] hex color.
  ///
  /// Example usage:
  /// ```dart
  /// String color = await _barkoder.getARHeaderTextColorNonSelected();
  /// print('Header non-selected text color: $color');
  /// ```
  Future<String> getARHeaderTextColorNonSelected() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderTextColorNonSelected');
  }

  /// Retrieves the horizontal margin for AR header text.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double margin = await _barkoder.getARHeaderHorizontalTextMargin();
  /// print('Header horizontal margin: $margin');
  /// ```
  Future<double> getARHeaderHorizontalTextMargin() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderHorizontalTextMargin');
  }

  /// Retrieves the vertical margin for AR header text.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double margin = await _barkoder.getARHeaderVerticalTextMargin();
  /// print('Header vertical margin: $margin');
  /// ```
  Future<double> getARHeaderVerticalTextMargin() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderVerticalTextMargin');
  }

  /// Retrieves the format string used for AR header text.
  ///
  /// Returns a [Future] that completes with a [String] value.
  ///
  /// Example usage:
  /// ```dart
  /// String format = await _barkoder.getARHeaderTextFormat();
  /// print('Header text format: $format');
  /// ```
  Future<String> getARHeaderTextFormat() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc));
    }
    return await _methodChannel.invokeMethod('getARHeaderTextFormat');
  }

  /// Retrieves the power saving mode level.
  ///
  /// Returns a [Future] that completes with an integer representing the power saving mode level.
  ///
  /// Example usage:
  /// ```dart
  /// int powerSavingMode = await _barkoder.getPowerSavingMode;
  /// print('Power saving mode: $powerSavingMode');
  /// ```
  Future<int> get getPowerSavingMode async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getPowerSavingMode');
  }

  /// Power saving mode level. Higher values reduce CPU/battery usage by limiting frame processing. 0 = disabled (no constraints).
  ///
  /// [powerSavingMode]: An integer representing the power saving mode level.
  ///
  /// Example usage:
  /// ```dart
  /// int powerSavingMode = 1; // Example power saving mode level
  /// await _barkoder.setPowerSavingMode(powerSavingMode);
  /// print('Power saving mode set to: $powerSavingMode');
  /// ```
  Future<void> setPowerSavingMode(int powerSavingMode) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod(
        'setPowerSavingMode', powerSavingMode);
  }

  /// Retrieves the Device ID.
  ///
  /// Returns a [Future] that completes with a [String] value.
  ///
  /// Example usage:
  /// ```dart
  /// String deviceId = await _barkoder.getDeviceId();
  /// print('Device ID: $deviceId');
  /// ```
  Future<String> get getDeviceId async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDeviceId');
  }

  void _clearScanningResultsStreamSubscription() {
    _scanningResultsStreamSubscription?.cancel();
    _scanningResultsStreamSubscription = null;
  }

  /// Sets the corner radius (in points) of everything drawn outside AR mode: barcode locations, frame candidates
  /// and the outlines in result images. 0 gives sharp corners. Default is 4.
  ///
  /// [value]: The corner radius in points.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setLocationCornerRadius(4.0);
  /// ```
  Future<void> setLocationCornerRadius(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setLocationCornerRadius', value);
  }

  /// Retrieves the corner radius (in points) of everything drawn outside AR mode.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double cornerRadius = await _barkoder.getLocationCornerRadius();
  /// print('cornerRadius: $cornerRadius');
  /// ```
  Future<double> getLocationCornerRadius() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getLocationCornerRadius');
  }

  /// Shows a gray outline where the decoder sees a barcode it hasn't read yet. The outline appears once the barcode
  /// has been seen for about 1 second (camera scanning only).
  ///
  /// [value]: A boolean indicating whether to show frame candidates.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setShowFrameCandidates(true);
  /// ```
  Future<void> setShowFrameCandidates(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setShowFrameCandidates', value);
  }

  /// Retrieves whether frame candidates (barcodes seen but not read yet) are shown.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool showFrameCandidates = await _barkoder.getShowFrameCandidates();
  /// print('showFrameCandidates: $showFrameCandidates');
  /// ```
  Future<bool> getShowFrameCandidates() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getShowFrameCandidates');
  }

  /// Enables or disables auto boost: while the user keeps aiming at a barcode the decoder sees but can't read, some
  /// frames decode it with stronger settings. Applies to the whole app. A result from a boosted frame has
  /// `extra['boosted'] == '1'`.
  ///
  /// [value]: A boolean indicating whether to enable auto boost.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setAutoBoostEnabled(true);
  /// ```
  Future<void> setAutoBoostEnabled(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setAutoBoostEnabled', value);
  }

  /// Retrieves whether auto boost is enabled.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool autoBoostEnabled = await _barkoder.isAutoBoostEnabled();
  /// print('autoBoostEnabled: $autoBoostEnabled');
  /// ```
  Future<bool> isAutoBoostEnabled() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('isAutoBoostEnabled');
  }

  /// With result confirmation on: a barcode still being confirmed starts its confirmation over when another barcode
  /// is read and it hasn't been read for this many milliseconds. 0 turns it off (default).
  ///
  /// [value]: The time in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setResultConfirmationResetOnNewBarcodeMs(300);
  /// ```
  Future<void> setResultConfirmationResetOnNewBarcodeMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setResultConfirmationResetOnNewBarcodeMs', value);
  }

  /// Retrieves the time (in milliseconds) after which a barcode still being confirmed starts its confirmation over
  /// when another barcode is read.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int resetMs = await _barkoder.getResultConfirmationResetOnNewBarcodeMs();
  /// print('resetMs: $resetMs');
  /// ```
  Future<int> getResultConfirmationResetOnNewBarcodeMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getResultConfirmationResetOnNewBarcodeMs');
  }

  /// Sets the scan layout: the layout JSON, or the layout editor's packed form, as one string. An empty string
  /// removes the layout. Needs the OCR Text licence and the custom option `enable_ocr_functionality` set to 1.
  /// Every label comes back as one result of the layout type (barcodeType 44).
  ///
  /// [value]: The scan layout as one string.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setScanLayout('{...}');
  /// ```
  Future<void> setScanLayout(String value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setScanLayout', value);
  }

  /// Retrieves the scan layout that is set; an empty string when there is none.
  ///
  /// Returns a [Future] that completes with a [String] value.
  ///
  /// Example usage:
  /// ```dart
  /// String scanLayout = await _barkoder.getScanLayout();
  /// print('scanLayout: $scanLayout');
  /// ```
  Future<String> getScanLayout() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getScanLayout');
  }

  /// Enables or disables the use of the gyroscope for AR tracking, which helps on fast turns and through blurred
  /// frames.
  ///
  /// [value]: A boolean indicating whether to use the gyroscope.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARUseGyroscope(true);
  /// ```
  Future<void> setARUseGyroscope(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARUseGyroscope', value);
  }

  /// Retrieves whether the gyroscope is used for AR tracking.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool useGyroscope = await _barkoder.getARUseGyroscope();
  /// print('useGyroscope: $useGyroscope');
  /// ```
  Future<bool> getARUseGyroscope() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARUseGyroscope');
  }

  /// Sets whether a barcode's AR box is hidden while the barcode is outside where the decoder reads (outside the
  /// region of interest, off the scan line, or away from the centre with center scan). Default is true.
  ///
  /// [value]: A boolean indicating whether to hide the box.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARHideOutsideScanArea(true);
  /// ```
  Future<void> setARHideOutsideScanArea(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARHideOutsideScanArea', value);
  }

  /// Retrieves whether a barcode's AR box is hidden while the barcode is outside where the decoder reads.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool hideOutsideScanArea = await _barkoder.getARHideOutsideScanArea();
  /// print('hideOutsideScanArea: $hideOutsideScanArea');
  /// ```
  Future<bool> getARHideOutsideScanArea() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARHideOutsideScanArea');
  }

  /// Sets the corner radius of the AR boxes in points (scan layout boxes too). 0 gives sharp corners. Default is 4.
  ///
  /// [value]: The corner radius in points.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARCornerRadius(4.0);
  /// ```
  Future<void> setARCornerRadius(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARCornerRadius', value);
  }

  /// Retrieves the corner radius of the AR boxes in points.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double cornerRadius = await _barkoder.getARCornerRadius();
  /// print('cornerRadius: $cornerRadius');
  /// ```
  Future<double> getARCornerRadius() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARCornerRadius');
  }

  /// Scan layouts in AR mode: returns the label by itself, without Accept / Reset buttons, once every field is
  /// confirmed, or 10 seconds after it was first read when its required fields are read.
  ///
  /// [value]: A boolean indicating whether to accept labels automatically.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARScanLayoutAutoAccept(true);
  /// ```
  Future<void> setARScanLayoutAutoAccept(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARScanLayoutAutoAccept', value);
  }

  /// Retrieves whether scan layout labels are returned by themselves in AR mode, without Accept / Reset buttons.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool autoAccept = await _barkoder.getARScanLayoutAutoAccept();
  /// print('autoAccept: $autoAccept');
  /// ```
  Future<bool> getARScanLayoutAutoAccept() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARScanLayoutAutoAccept');
  }

  /// Scan layouts in AR mode: writes a text field's value inside its box. False writes it above the box, like a
  /// header. Default is true.
  ///
  /// [value]: A boolean indicating whether to write the value inside the box.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARScanLayoutTextInside(true);
  /// ```
  Future<void> setARScanLayoutTextInside(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARScanLayoutTextInside', value);
  }

  /// Retrieves whether a scan layout text field's value is written inside its box in AR mode.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool textInside = await _barkoder.getARScanLayoutTextInside();
  /// print('textInside: $textInside');
  /// ```
  Future<bool> getARScanLayoutTextInside() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARScanLayoutTextInside');
  }

  /// Sets how gently an AR box starts gliding (0 to 1). Works like a CSS cubic-bezier curve together with the
  /// deceleration.
  ///
  /// [value]: A value from 0 to 1.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARLocationTransitionAcceleration(0.3);
  /// ```
  Future<void> setARLocationTransitionAcceleration(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARLocationTransitionAcceleration', value);
  }

  /// Retrieves how gently an AR box starts gliding (0 to 1).
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double acceleration = await _barkoder.getARLocationTransitionAcceleration();
  /// print('acceleration: $acceleration');
  /// ```
  Future<double> getARLocationTransitionAcceleration() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARLocationTransitionAcceleration');
  }

  /// Sets how gently an AR box stops gliding (0 to 1).
  ///
  /// [value]: A value from 0 to 1.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARLocationTransitionDeceleration(0.5);
  /// ```
  Future<void> setARLocationTransitionDeceleration(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARLocationTransitionDeceleration', value);
  }

  /// Retrieves how gently an AR box stops gliding (0 to 1).
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double deceleration = await _barkoder.getARLocationTransitionDeceleration();
  /// print('deceleration: $deceleration');
  /// ```
  Future<double> getARLocationTransitionDeceleration() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARLocationTransitionDeceleration');
  }

  /// Sets how long a new AR box takes to fade in, in milliseconds.
  ///
  /// [value]: The duration in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARAppearDurationMs(150);
  /// ```
  Future<void> setARAppearDurationMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARAppearDurationMs', value);
  }

  /// Retrieves how long a new AR box takes to fade in, in milliseconds.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int appearDurationMs = await _barkoder.getARAppearDurationMs();
  /// print('appearDurationMs: $appearDurationMs');
  /// ```
  Future<int> getARAppearDurationMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARAppearDurationMs');
  }

  /// Sets the size a new AR box starts at, as a percent of the box: above 100 it shrinks onto the barcode, below
  /// 100 it grows.
  ///
  /// [value]: The start size as a percent of the box.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARAppearStartPercent(108);
  /// ```
  Future<void> setARAppearStartPercent(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARAppearStartPercent', value);
  }

  /// Retrieves the size a new AR box starts at, as a percent of the box.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int appearStartPercent = await _barkoder.getARAppearStartPercent();
  /// print('appearStartPercent: $appearStartPercent');
  /// ```
  Future<int> getARAppearStartPercent() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARAppearStartPercent');
  }

  /// Sets how a new AR box settles onto the barcode: 0 smoothstep, 1 linear, 2 to 4 ease-out (quadratic, cubic,
  /// quintic).
  ///
  /// [value]: The curve, 0 to 4.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARAppearCurve(0);
  /// ```
  Future<void> setARAppearCurve(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARAppearCurve', value);
  }

  /// Retrieves how a new AR box settles onto the barcode: 0 smoothstep, 1 linear, 2 to 4 ease-out.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int appearCurve = await _barkoder.getARAppearCurve();
  /// print('appearCurve: $appearCurve');
  /// ```
  Future<int> getARAppearCurve() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARAppearCurve');
  }

  /// Sets the camera speed (percent of the image per frame) below which an AR box hidden after a fast move shows
  /// again. 0 shows it at once.
  ///
  /// [value]: The speed as a percent of the image per frame.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARRevealMaxSpeedPercent(2.0);
  /// ```
  Future<void> setARRevealMaxSpeedPercent(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARRevealMaxSpeedPercent', value);
  }

  /// Retrieves the camera speed (percent of the image per frame) below which a hidden AR box shows again.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double revealMaxSpeed = await _barkoder.getARRevealMaxSpeedPercent();
  /// print('revealMaxSpeed: $revealMaxSpeed');
  /// ```
  Future<double> getARRevealMaxSpeedPercent() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARRevealMaxSpeedPercent');
  }

  /// Sets how far (in barcode sizes) an AR box glides to a corrected position; farther, it's drawn anew. 0 never
  /// glides.
  ///
  /// [value]: The distance in barcode sizes.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARGlideMaxJump(2.0);
  /// ```
  Future<void> setARGlideMaxJump(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARGlideMaxJump', value);
  }

  /// Retrieves how far (in barcode sizes) an AR box glides to a corrected position.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double glideMaxJump = await _barkoder.getARGlideMaxJump();
  /// print('glideMaxJump: $glideMaxJump');
  /// ```
  Future<double> getARGlideMaxJump() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARGlideMaxJump');
  }

  /// Lets the decoder skip the codes AR tracking holds steadily, so each frame it only looks for new codes (much
  /// less work with many codes in view). A skipped code is still read again every skipRefreshMs. Default is true.
  ///
  /// [value]: A boolean indicating whether to skip the codes AR tracking holds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARSkipTrackedRegions(true);
  /// ```
  Future<void> setARSkipTrackedRegions(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARSkipTrackedRegions', value);
  }

  /// Retrieves whether the decoder skips the codes AR tracking holds steadily.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool skipTrackedRegions = await _barkoder.getARSkipTrackedRegions();
  /// print('skipTrackedRegions: $skipTrackedRegions');
  /// ```
  Future<bool> getARSkipTrackedRegions() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARSkipTrackedRegions');
  }

  /// With the skip on (setARSkipTrackedRegions): a skipped code is read again this long after its last read, in
  /// milliseconds (give or take a fifth per code). Default is 1500.
  ///
  /// [value]: The time in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARSkipRefreshMs(1500);
  /// ```
  Future<void> setARSkipRefreshMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARSkipRefreshMs', value);
  }

  /// Retrieves how long after its last read a skipped code is read again, in milliseconds.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int skipRefreshMs = await _barkoder.getARSkipRefreshMs();
  /// print('skipRefreshMs: $skipRefreshMs');
  /// ```
  Future<int> getARSkipRefreshMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARSkipRefreshMs');
  }

  /// With the skip on: the decoder stops after this many results per frame (only new codes are left to find). 0
  /// keeps 200, as without the skip. Default is 0.
  ///
  /// [value]: The number of results; 0 for 200.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARSkipMaxResults(20);
  /// ```
  Future<void> setARSkipMaxResults(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARSkipMaxResults', value);
  }

  /// Retrieves the decoder's results limit per frame while the skip is on (0: 200).
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int skipMaxResults = await _barkoder.getARSkipMaxResults();
  /// print('skipMaxResults: $skipMaxResults');
  /// ```
  Future<int> getARSkipMaxResults() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARSkipMaxResults');
  }

  /// With the skip on: codes are skipped only while the camera moves slower than this percent of the image's long
  /// side per frame; faster, every code is read. Default is 5.
  ///
  /// [value]: The speed as a percent of the image per frame.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARSkipMaxSpeedPercent(5.0);
  /// ```
  Future<void> setARSkipMaxSpeedPercent(double value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARSkipMaxSpeedPercent', value);
  }

  /// Retrieves the camera speed (percent of the image's long side per frame) below which codes are skipped.
  ///
  /// Returns a [Future] that completes with a [double] value.
  ///
  /// Example usage:
  /// ```dart
  /// double skipMaxSpeed = await _barkoder.getARSkipMaxSpeedPercent();
  /// print('skipMaxSpeed: $skipMaxSpeed');
  /// ```
  Future<double> getARSkipMaxSpeedPercent() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARSkipMaxSpeedPercent');
  }

  /// With the skip on: codes are also skipped while the camera moves, as long as their look was confirmed in the
  /// last 300 ms (a blurred look isn't, so a fast pan reads them again). False skips them only while the camera is
  /// still. Default is false.
  ///
  /// [value]: A boolean indicating whether to skip codes while the camera moves.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARSkipLookWhileMoving(true);
  /// ```
  Future<void> setARSkipLookWhileMoving(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARSkipLookWhileMoving', value);
  }

  /// Retrieves whether codes are also skipped while the camera moves.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool lookWhileMoving = await _barkoder.getARSkipLookWhileMoving();
  /// print('lookWhileMoving: $lookWhileMoving');
  /// ```
  Future<bool> getARSkipLookWhileMoving() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARSkipLookWhileMoving');
  }

  /// With the skip on: the box of a code the decoder skipped on its last frame is drawn a shade darker. Default is
  /// false.
  ///
  /// [value]: A boolean indicating whether to draw skipped codes a shade darker.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARShowSkippedShade(false);
  /// ```
  Future<void> setARShowSkippedShade(bool value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARShowSkippedShade', value);
  }

  /// Retrieves whether the box of a skipped code is drawn a shade darker.
  ///
  /// Returns a [Future] that completes with a [bool] value.
  ///
  /// Example usage:
  /// ```dart
  /// bool showSkippedShade = await _barkoder.getARShowSkippedShade();
  /// print('showSkippedShade: $showSkippedShade');
  /// ```
  Future<bool> getARShowSkippedShade() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARShowSkippedShade');
  }

  /// Sets how far ahead (at most, in milliseconds) an AR box is drawn along its motion, making up for the camera's
  /// delay. 0 draws it where its camera frame had it. Default is 120.
  ///
  /// [value]: The time in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARPredictionMaxMs(120);
  /// ```
  Future<void> setARPredictionMaxMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARPredictionMaxMs', value);
  }

  /// Sets AR mode's decoding timeout in milliseconds: a frame's decode stops after this long. Used instead of the
  /// decoder's decoding timeout. 0 means no limit. Default is 400.
  ///
  /// [value]: The time in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setARDecodingTimeoutMs(400);
  /// ```
  Future<void> setARDecodingTimeoutMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setARDecodingTimeoutMs', value);
  }

  /// Retrieves how far ahead (at most, in milliseconds) an AR box is drawn along its motion.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int predictionMaxMs = await _barkoder.getARPredictionMaxMs();
  /// print('predictionMaxMs: $predictionMaxMs');
  /// ```
  Future<int> getARPredictionMaxMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARPredictionMaxMs');
  }

  /// Retrieves AR mode's decoding timeout in milliseconds.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int decodingTimeoutMs = await _barkoder.getARDecodingTimeoutMs();
  /// print('decodingTimeoutMs: $decodingTimeoutMs');
  /// ```
  Future<int> getARDecodingTimeoutMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getARDecodingTimeoutMs');
  }

  /// Sets the QR decoding effort: -1 by decoding speed (default), 0 to 3.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setQrEffort(1);
  /// ```
  Future<void> setQrEffort(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrEffort', value);
  }

  /// Retrieves the QR decoding effort.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int qrEffort = await _barkoder.getQrEffort();
  /// print('qrEffort: $qrEffort');
  /// ```
  Future<int> getQrEffort() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getQrEffort');
  }

  /// Sets the QR module grid pass on unread 2D regions: -1 by decoding speed (default), 0 off, 1 to 3.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setQrSmartGrid(1);
  /// ```
  Future<void> setQrSmartGrid(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrSmartGrid', value);
  }

  /// Retrieves the QR module grid pass level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int qrSmartGrid = await _barkoder.getQrSmartGrid();
  /// print('qrSmartGrid: $qrSmartGrid');
  /// ```
  Future<int> getQrSmartGrid() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getQrSmartGrid');
  }

  /// Sets QR deblurring for blurred symbols: 0 off (default), 1 fast to 3 best and slowest.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setQrDeblur(1);
  /// ```
  Future<void> setQrDeblur(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setQrDeblur', value);
  }

  /// Retrieves the QR deblurring level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int qrDeblur = await _barkoder.getQrDeblur();
  /// print('qrDeblur: $qrDeblur');
  /// ```
  Future<int> getQrDeblur() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getQrDeblur');
  }

  /// Sets the Datamatrix decoding effort: -1 by decoding speed (default), 0 to 2.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setDatamatrixEffort(1);
  /// ```
  Future<void> setDatamatrixEffort(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDatamatrixEffort', value);
  }

  /// Retrieves the Datamatrix decoding effort.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int datamatrixEffort = await _barkoder.getDatamatrixEffort();
  /// print('datamatrixEffort: $datamatrixEffort');
  /// ```
  Future<int> getDatamatrixEffort() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDatamatrixEffort');
  }

  /// Sets the Datamatrix module grid pass on unread 2D regions: -1 by decoding speed (default), 0 off, 1 to 3.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setDatamatrixSmartGrid(1);
  /// ```
  Future<void> setDatamatrixSmartGrid(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDatamatrixSmartGrid', value);
  }

  /// Retrieves the Datamatrix module grid pass level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int datamatrixSmartGrid = await _barkoder.getDatamatrixSmartGrid();
  /// print('datamatrixSmartGrid: $datamatrixSmartGrid');
  /// ```
  Future<int> getDatamatrixSmartGrid() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDatamatrixSmartGrid');
  }

  /// Sets Datamatrix deblurring for blurred symbols: 0 off (default), 1 fast to 3 best and slowest.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setDatamatrixDeblur(1);
  /// ```
  Future<void> setDatamatrixDeblur(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDatamatrixDeblur', value);
  }

  /// Retrieves the Datamatrix deblurring level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int datamatrixDeblur = await _barkoder.getDatamatrixDeblur();
  /// print('datamatrixDeblur: $datamatrixDeblur');
  /// ```
  Future<int> getDatamatrixDeblur() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDatamatrixDeblur');
  }

  /// Sets the PDF417 decoding effort (also MicroPDF417): -1 by decoding speed (default), 0 to 3.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setPdf417Effort(1);
  /// ```
  Future<void> setPdf417Effort(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setPdf417Effort', value);
  }

  /// Retrieves the PDF417 decoding effort.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int pdf417Effort = await _barkoder.getPdf417Effort();
  /// print('pdf417Effort: $pdf417Effort');
  /// ```
  Future<int> getPdf417Effort() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getPdf417Effort');
  }

  /// Sets PDF417 deblurring for blurred symbols: 0 off (default), 1 fast to 3 best and slowest.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setPdf417Deblur(1);
  /// ```
  Future<void> setPdf417Deblur(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setPdf417Deblur', value);
  }

  /// Retrieves the PDF417 deblurring level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int pdf417Deblur = await _barkoder.getPdf417Deblur();
  /// print('pdf417Deblur: $pdf417Deblur');
  /// ```
  Future<int> getPdf417Deblur() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getPdf417Deblur');
  }

  /// Sets the Aztec module grid pass on unread 2D regions (also Aztec Compact): -1 by decoding speed (default), 0
  /// off, 1 to 3.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setAztecSmartGrid(1);
  /// ```
  Future<void> setAztecSmartGrid(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setAztecSmartGrid', value);
  }

  /// Retrieves the Aztec module grid pass level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int aztecSmartGrid = await _barkoder.getAztecSmartGrid();
  /// print('aztecSmartGrid: $aztecSmartGrid');
  /// ```
  Future<int> getAztecSmartGrid() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getAztecSmartGrid');
  }

  /// Sets Aztec deblurring for blurred symbols (also Aztec Compact): 0 off (default), 1 to 2 best and slowest.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setAztecDeblur(1);
  /// ```
  Future<void> setAztecDeblur(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setAztecDeblur', value);
  }

  /// Retrieves the Aztec deblurring level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int aztecDeblur = await _barkoder.getAztecDeblur();
  /// print('aztecDeblur: $aztecDeblur');
  /// ```
  Future<int> getAztecDeblur() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getAztecDeblur');
  }

  /// Sets Code 128 deblurring: 0 off, 1 fast, 2 normal, 3 slow.
  ///
  /// [value]: The level.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setCode128Deblur(1);
  /// ```
  Future<void> setCode128Deblur(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setCode128Deblur', value);
  }

  /// Sets the decoding timeout in milliseconds: a frame's decode stops after this long. 0 means no limit (default). AR mode uses setARDecodingTimeoutMs instead.
  ///
  /// [value]: The time in milliseconds.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setDecodingTimeoutMs(500);
  /// ```
  Future<void> setDecodingTimeoutMs(int value) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setDecodingTimeoutMs', value);
  }

  /// Retrieves the Code 128 deblurring level.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int code128Deblur = await _barkoder.getCode128Deblur();
  /// print('code128Deblur: $code128Deblur');
  /// ```
  Future<int> getCode128Deblur() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getCode128Deblur');
  }

  /// Retrieves the decoding timeout in milliseconds.
  ///
  /// Returns a [Future] that completes with a [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int decodingTimeoutMs = await _barkoder.getDecodingTimeoutMs();
  /// print('decodingTimeoutMs: $decodingTimeoutMs');
  /// ```
  Future<int> getDecodingTimeoutMs() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getDecodingTimeoutMs');
  }

  /// Registers a callback for the state of the scan layout Reset / Accept buttons (scan layouts in AR mode).
  /// It's called whenever the buttons' state changes or a field is confirmed, also when the buttons are hidden
  /// and with auto accept. Set the buttons up with [configureScanLayoutButtons].
  ///
  /// [handler]: Function that receives the [BarkoderScanLayoutState].
  ///
  /// Example usage:
  /// ```dart
  /// _barkoder.onScanLayoutStateChanged((state) {
  ///   print('Fields read: ${state.fieldsRead} of ${state.fieldCount}');
  /// });
  /// ```
  void onScanLayoutStateChanged(void Function(BarkoderScanLayoutState state) handler) {
    _scanLayoutStateSubscription?.cancel();
    _scanLayoutStateSubscription = _uiEventsStream.listen((event) {
      if (event is! String || !event.startsWith('{')) return;
      final Map<String, dynamic> eventMap = json.decode(event);
      if (eventMap['event'] == 'scanLayoutStateChanged') {
        handler(BarkoderScanLayoutState.fromJson(eventMap));
      }
    });
  }

  /// Checks a scan layout without setting it.
  ///
  /// [layout]: The scan layout as one string.
  ///
  /// Returns a [Future] that completes with an empty string when the layout can be used, otherwise with what's
  /// wrong with it.
  ///
  /// Example usage:
  /// ```dart
  /// String error = await _barkoder.checkScanLayout(layoutJson);
  /// print(error.isEmpty ? 'Layout is fine' : 'Layout error: $error');
  /// ```
  Future<String> checkScanLayout(String layout) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('checkScanLayout', layout);
  }

  /// Drops the scan layout label being collected; the next frame starts a new one. In AR mode this is the Reset
  /// button.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.resetScanLayout();
  /// ```
  Future<void> resetScanLayout() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('resetScanLayout');
  }

  /// Returns the scan layout label collected so far (once its required fields are read) and starts the next one.
  /// In AR mode this is the Accept button.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.acceptScanLayout();
  /// ```
  Future<void> acceptScanLayout() {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('acceptScanLayout');
  }

  /// Configures the Reset / Accept buttons shown inside the preview for scan layouts in AR mode.
  /// Every parameter is optional; one left out keeps its default. Color strings are hex (e.g., "#3472c9"), and
  /// icon strings are Base64. Their state comes through [onScanLayoutStateChanged].
  ///
  /// [visible]: Show the buttons. False hides them so the app can draw its own; the state still comes.
  /// [frame]: Position and size of the buttons in points, inside the scanner view. Default: at the bottom,
  /// centred, about 80 % of the width, 46 points high.
  /// [resetTitle], [acceptTitle]: Button titles. Default "Reset" and "Accept".
  /// [resetIcon], [acceptIcon]: Button icons as Base64-encoded image strings.
  /// [titleColor]: Title color; default white.
  /// [resetColor]: Reset button color; default red.
  /// [acceptColorWaiting]: Accept button color while required fields aren't read yet (the button is disabled);
  /// default dark gray.
  /// [acceptColorRequired]: Accept button color when the required fields are read but an optional one isn't;
  /// default orange.
  /// [acceptColorComplete]: Accept button color when every field is read; default green.
  /// [cornerRadius]: Corner radius of the buttons in points. Default 12.
  ///
  Future<void> configureScanLayoutButtons({
    bool? visible,
    Rect? frame,
    String? resetTitle,
    String? acceptTitle,
    String? resetIcon, // base64 string
    String? acceptIcon, // base64 string
    String? titleColor,
    String? resetColor,
    String? acceptColorWaiting,
    String? acceptColorRequired,
    String? acceptColorComplete,
    double? cornerRadius,
  }) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
        code: BarkoderErrors.barkoderViewNotMounted,
        message: BarkoderErrors.barkodeViewNotMountedDesc,
      ));
    }

    final Map<String, dynamic> arguments = {
      'visible': visible,
      'frame': frame != null
          ? {'x': frame.left, 'y': frame.top, 'width': frame.width, 'height': frame.height}
          : null,
      'resetTitle': resetTitle,
      'acceptTitle': acceptTitle,
      'resetIcon': resetIcon,
      'acceptIcon': acceptIcon,
      'titleColor': titleColor,
      'resetColor': resetColor,
      'acceptColorWaiting': acceptColorWaiting,
      'acceptColorRequired': acceptColorRequired,
      'acceptColorComplete': acceptColorComplete,
      'cornerRadius': cornerRadius,
    };
    arguments.removeWhere((key, value) => value == null);

    return _methodChannel.invokeMethod('configureScanLayoutButtons', arguments);
  }

  /// Meters auto exposure on the middle of the region of interest instead of the camera's own metering.
  ///
  /// [sizePercent]: The metered area as a percent of the region (for example 30). 0 turns it off (default).
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setRoiExposureMetering(30);
  /// ```
  Future<void> setRoiExposureMetering(int sizePercent) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setRoiExposureMetering', sizePercent);
  }

  /// Sets the OCR Text recognition languages; the order is the priority. An empty list uses the recognizer's
  /// defaults. [getAvailableTextLanguages] lists the codes this build accepts.
  ///
  /// [languages]: Language codes, for example ['en', 'de'].
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setOcrTextLanguages(['en', 'de']);
  /// ```
  Future<void> setOcrTextLanguages(List<String> languages) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setOcrTextLanguages', languages);
  }

  /// Retrieves the OCR Text recognition languages.
  ///
  /// Returns a [Future] that completes with a [List<String>] of language codes.
  ///
  /// Example usage:
  /// ```dart
  /// List<String> languages = await _barkoder.getOcrTextLanguages();
  /// print('OCR languages: $languages');
  /// ```
  Future<List<String>> getOcrTextLanguages() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final languages = await _methodChannel.invokeMethod('getOcrTextLanguages');
    return List<String>.from(languages ?? []);
  }

  /// Retrieves the OCR Text recognition languages this build can read, the codes [setOcrTextLanguages] accepts.
  /// Empty without the OCR Text decoder.
  ///
  /// Returns a [Future] that completes with a [List<String>] of language codes.
  ///
  /// Example usage:
  /// ```dart
  /// List<String> available = await _barkoder.getAvailableTextLanguages();
  /// print('Available OCR languages: $available');
  /// ```
  Future<List<String>> getAvailableTextLanguages() async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final languages = await _methodChannel.invokeMethod('getAvailableTextLanguages');
    return List<String>.from(languages ?? []);
  }

  /// Adds an ML model (a .bkm file) for the given type from a file path.
  ///
  /// [type]: The model type.
  /// [path]: The path of the model file.
  /// [name]: Optional name for the model.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult]: `result` is the model's index within its
  /// type, -1 refused, -2 a model of another type; `error` has the reason.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult added = await _barkoder.addMLModelFile(BarkoderMLModelType.locator, modelPath);
  /// print('Model index: ${added.result} ${added.error}');
  /// ```
  Future<BarkoderMLModelResult> addMLModelFile(BarkoderMLModelType type, String path, {String? name}) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('addMLModelFile', {'type': type.index, 'path': path, 'name': name});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Adds an ML model for the given type from its bytes.
  ///
  /// [type]: The model type.
  /// [data]: The model's bytes.
  /// [name]: Optional name for the model.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult], like [addMLModelFile].
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult added = await _barkoder.addMLModelData(BarkoderMLModelType.locator, modelBytes);
  /// print('Model index: ${added.result} ${added.error}');
  /// ```
  Future<BarkoderMLModelResult> addMLModelData(BarkoderMLModelType type, Uint8List data, {String? name}) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('addMLModelData', {'type': type.index, 'data': data, 'name': name});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Adds every ML model of the given type in a folder.
  ///
  /// [type]: The model type.
  /// [path]: The path of the folder.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult]: `result` is how many models of that type
  /// are now available, -1 when the folder can't be read; `error` lists the refused files.
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult added = await _barkoder.addMLModelFolder(BarkoderMLModelType.locator, folderPath);
  /// print('Models available: ${added.result}');
  /// ```
  Future<BarkoderMLModelResult> addMLModelFolder(BarkoderMLModelType type, String path) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('addMLModelFolder', {'type': type.index, 'path': path});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Selects the ML model of the given type by its index (0 = the built-in default).
  ///
  /// [type]: The model type.
  /// [index]: The model's index within its type.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult]: `result` 0, or -1 with the reason in
  /// `error` (the current model stays selected).
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult selected = await _barkoder.setMLModel(BarkoderMLModelType.locator, 1);
  /// print('Selected: ${selected.result} ${selected.error}');
  /// ```
  Future<BarkoderMLModelResult> setMLModel(BarkoderMLModelType type, int index) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('setMLModel', {'type': type.index, 'index': index});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Selects the ML model of the given type by its name.
  ///
  /// [type]: The model type.
  /// [name]: The model's name.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult], like [setMLModel].
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult selected = await _barkoder.setMLModelByName(BarkoderMLModelType.locator, 'my_model');
  /// print('Selected: ${selected.result} ${selected.error}');
  /// ```
  Future<BarkoderMLModelResult> setMLModelByName(BarkoderMLModelType type, String name) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('setMLModelByName', {'type': type.index, 'name': name});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Retrieves how many ML models of the given type there are (built-in plus added).
  ///
  /// [type]: The model type.
  ///
  /// Returns a [Future] that completes with an [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int count = await _barkoder.getMLModelCount(BarkoderMLModelType.locator);
  /// print('Locator models: $count');
  /// ```
  Future<int> getMLModelCount(BarkoderMLModelType type) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMLModelCount', type.index);
  }

  /// Retrieves information about the ML model of the given type at the given index (name, source, state, ...).
  ///
  /// [type]: The model type.
  /// [index]: The model's index within its type.
  ///
  /// Returns a [Future] that completes with the model's information, or null for a wrong index.
  ///
  /// Example usage:
  /// ```dart
  /// Map<String, dynamic>? info = await _barkoder.getMLModelInfo(BarkoderMLModelType.locator, 0);
  /// print('Model: ${info?['name']}');
  /// ```
  Future<Map<String, dynamic>?> getMLModelInfo(BarkoderMLModelType type, int index) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final String? info = await _methodChannel.invokeMethod('getMLModelInfo', {'type': type.index, 'index': index});
    return info != null ? json.decode(info) : null;
  }

  /// Retrieves the index of the selected ML model of the given type (0 = the built-in default, -1 when there is
  /// no model of that type).
  ///
  /// [type]: The model type.
  ///
  /// Returns a [Future] that completes with an [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int selected = await _barkoder.getMLModel(BarkoderMLModelType.locator);
  /// print('Selected locator model: $selected');
  /// ```
  Future<int> getMLModel(BarkoderMLModelType type) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getMLModel', type.index);
  }

  /// Sets how a 1D barcode type is read: the SDK's choice (default), by segments, along lines, or both. Barcode types
  /// that aren't 1D ignore it. UPC-A / UPC-E / UPC-E1 / EAN-13 / EAN-8, ITF / ITF-14 and Code 39 / Code 32 share one
  /// decoder each, which uses the union of their methods.
  ///
  /// [type]: The barcode type.
  /// [method]: How it's read.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setBarcodeTypeDecodingMethod(BarcodeType.code128, BarkoderDecodingMethod.line);
  /// ```
  Future<void> setBarcodeTypeDecodingMethod(BarcodeType type, BarkoderDecodingMethod method) {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return _methodChannel.invokeMethod('setBarcodeTypeDecodingMethod', {'type': type.index, 'method': method.index});
  }

  /// Retrieves how a 1D barcode type is read.
  ///
  /// [type]: The barcode type.
  ///
  /// Returns a [Future] that completes with a [BarkoderDecodingMethod].
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderDecodingMethod method = await _barkoder.getBarcodeTypeDecodingMethod(BarcodeType.code128);
  /// print('Code 128 decoding method: $method');
  /// ```
  Future<BarkoderDecodingMethod> getBarcodeTypeDecodingMethod(BarcodeType type) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final int method = await _methodChannel.invokeMethod('getBarcodeTypeDecodingMethod', type.index);
    return BarkoderDecodingMethod.values[method];
  }

  /// Sets a custom option of the barKoder lib whose value is text ([setCustomOption] is for numbers).
  ///
  /// [option]: The option's name.
  /// [value]: Its text.
  ///
  /// Returns a [Future] that completes with 0, or -1 when this lib doesn't know the option.
  ///
  /// Example usage:
  /// ```dart
  /// int result = await _barkoder.setCustomOptionString('option_name', 'value');
  /// ```
  Future<int> setCustomOptionString(String option, String value) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('setCustomOptionString', {'option': option, 'value': value});
  }

  /// Retrieves the text of a custom option set with [setCustomOptionString]; empty when the option isn't known or set.
  ///
  /// [option]: The option's name.
  ///
  /// Returns a [Future] that completes with a [String] value.
  ///
  /// Example usage:
  /// ```dart
  /// String value = await _barkoder.getCustomOptionString('option_name');
  /// ```
  Future<String> getCustomOptionString(String option) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final String? value = await _methodChannel.invokeMethod('getCustomOptionString', option);
    return value ?? '';
  }

  /// Sets a global option of the barKoder lib; it applies to every scanner in the app.
  ///
  /// [option]: The option.
  /// [value]: Its value.
  ///
  /// Returns a [Future] that completes with the lib's result code.
  ///
  /// Example usage:
  /// ```dart
  /// await _barkoder.setGlobalOption(BarkoderGlobalOption.maximumTotalThreads, 4);
  /// ```
  Future<int> setGlobalOption(BarkoderGlobalOption option, int value) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('setGlobalOption', {'option': option.value, 'value': value});
  }

  /// Retrieves a global option of the barKoder lib.
  ///
  /// [option]: The option.
  ///
  /// Returns a [Future] that completes with an [int] value.
  ///
  /// Example usage:
  /// ```dart
  /// int threads = await _barkoder.getGlobalOption(BarkoderGlobalOption.maximumTotalThreads);
  /// ```
  Future<int> getGlobalOption(BarkoderGlobalOption option) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    return await _methodChannel.invokeMethod('getGlobalOption', option.value);
  }

  /// Adds an ML model shipped inside the app: a Flutter asset (listed under `assets` in pubspec.yaml).
  ///
  /// [type]: The model type.
  /// [assetPath]: The asset, as in pubspec.yaml (for example 'assets/models/my_model.bkm').
  /// [name]: Optional name for the model.
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult], like [addMLModelFile].
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult added = await _barkoder.addMLModelAsset(BarkoderMLModelType.locator, 'assets/models/my_model.bkm');
  /// print('Model index: ${added.result} ${added.error}');
  /// ```
  Future<BarkoderMLModelResult> addMLModelAsset(BarkoderMLModelType type, String assetPath, {String? name}) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('addMLModelAsset', {'type': type.index, 'path': assetPath, 'name': name});
    return BarkoderMLModelResult.fromMap(result);
  }

  /// Adds every ML model of the given type in a folder of the app's Flutter assets.
  ///
  /// [type]: The model type.
  /// [assetFolder]: The folder, as in pubspec.yaml (for example 'assets/models').
  ///
  /// Returns a [Future] that completes with a [BarkoderMLModelResult], like [addMLModelFolder].
  ///
  /// Example usage:
  /// ```dart
  /// BarkoderMLModelResult added = await _barkoder.addMLModelAssets(BarkoderMLModelType.locator, 'assets/models');
  /// print('Models available: ${added.result}');
  /// ```
  Future<BarkoderMLModelResult> addMLModelAssets(BarkoderMLModelType type, String assetFolder) async {
    if (_isBarkoderViewNotMounted) {
      return Future.error(PlatformException(
          code: BarkoderErrors.barkoderViewNotMounted,
          message: BarkoderErrors.barkodeViewNotMountedDesc));
    }

    final result = await _methodChannel.invokeMethod('addMLModelAssets', {'type': type.index, 'path': assetFolder});
    return BarkoderMLModelResult.fromMap(result);
  }
}
