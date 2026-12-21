import Flutter
import UIKit
import Foundation
import BarkoderSDK
import Barkoder

@objc(BarkoderFlutterPlugin)
public class BarkoderFlutterPlugin: NSObject, FlutterPlugin {
        
    private static var VIEW_ID = "BarkoderNativeView"
        
    public static func register(with registrar: FlutterPluginRegistrar) {
        let viewFactory = BarkoderViewFactory(messenger: registrar.messenger())
        registrar.register(viewFactory, withId: BarkoderFlutterPlugin.VIEW_ID)
    }
        
}

public class BarkoderViewFactory: NSObject, FlutterPlatformViewFactory {
    let messenger: FlutterBinaryMessenger
    
    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        
        super.init()
    }
    
    public func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return BarkoderPlatformView(
            messenger: messenger,
            frame: frame,
            viewId: viewId,
            args: args
        )
    }
    
    public func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
    
}

final class EventSinkHandler: NSObject, FlutterStreamHandler {
    var sink: FlutterEventSink?

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        sink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        sink = nil
        return nil
    }
}

public class BarkoderPlatformView: NSObject, FlutterPlatformView {
    
    private static var BARKODER_CHANNEL_NAME = "barkoder_flutter"
    private static var SCANNING_RESULTS_EVENT_NAME = "barkoder_flutter_scanningResultsEvent";
    private static var UI_EVENTS_EVENT_NAME       = "barkoder_flutter_uiEvents"
    
    let viewId: Int64
    let messenger: FlutterBinaryMessenger
    let channel: FlutterMethodChannel
    let scanningResultsEvent: FlutterEventChannel
    var scanningResultsEventSink: FlutterEventSink?
    let uiEventsEvent: FlutterEventChannel
    let uiEventsHandler = EventSinkHandler()
    var barkoderView: BarkoderView
    
    init(
        messenger: FlutterBinaryMessenger,
        frame: CGRect,
        viewId: Int64,
        args: Any?
    ) {
        self.messenger = messenger
        self.viewId = viewId
        self.channel = FlutterMethodChannel(
            name: BarkoderPlatformView.BARKODER_CHANNEL_NAME,
            binaryMessenger: messenger
        )
        self.scanningResultsEvent = FlutterEventChannel(
            name: BarkoderPlatformView.SCANNING_RESULTS_EVENT_NAME,
            binaryMessenger: messenger
        )
        
        self.uiEventsEvent = FlutterEventChannel(
            name: BarkoderPlatformView.UI_EVENTS_EVENT_NAME,
            binaryMessenger: messenger
        )
        
        self.barkoderView = BarkoderView()
        
        super.init()
        
        createBarkoderConfig(args)
        setMethodCallHandler()
        scanningResultsEvent.setStreamHandler(self)
        uiEventsEvent.setStreamHandler(uiEventsHandler)
    }
    
    public func view() -> UIView {
        return barkoderView
    }
    
    private func setMethodCallHandler() {
        channel.setMethodCallHandler { [weak self] call, result in
            switch call.method {
            case "setZoomFactor":
                self?.setZoomFactor(call, result: result)
            case "setFlashEnabled":
                self?.setFlashEnabled(call, result: result)
            case "setPreviewMirrored":
                self?.setPreviewMirrored(call, result: result)
            case "startCamera":
                self?.startCamera(result)
            case "stopScanning":
                self?.stopScanning(result)
            case "pauseScanning":
                self?.pauseScanning(result)
            case "freezeScanning":
                self?.freezeScanning(result)
            case "unfreezeScanning":
                self?.unfreezeScanning(result)
            case "captureImage":
                self?.captureImage(result)
            case "setLocationLineColor":
                self?.setLocationLineColor(call, result: result)
            case "setLocationLineWidth":
                self?.setLocationLineWidth(call, result: result)
            case "setRoiLineColor":
                self?.setRoiLineColor(call, result: result)
            case "setRoiLineWidth":
                self?.setRoiLineWidth(call, result: result)
            case "setRoiOverlayBackgroundColor":
                self?.setRoiOverlayBackgroundColor(call, result: result)
            case "setCloseSessionOnResultEnabled":
                self?.setCloseSessionOnResultEnabled(call, result: result)
            case "setImageResultEnabled":
                self?.setImageResultEnabled(call, result: result)
            case "setLocationInImageResultEnabled":
                self?.setLocationInImageResultEnabled(call, result: result)
            case "setRegionOfInterest":
                self?.setRegionOfInterest(call, result: result)
            case "setThreadsLimit":
                self?.setThreadsLimit(call, result: result)
            case "setLocationInPreviewEnabled":
                self?.setLocationInPreviewEnabled(call, result: result)
            case "setPinchToZoomEnabled":
                self?.setPinchToZoomEnabled(call, result: result)
            case "setRegionOfInterestVisible":
                self?.setRegionOfInterestVisible(call, result: result)
            case "setBarkoderResolution":
                self?.setBarkoderResolution(call, result: result)
            case "setRoiCenterMark":
                self?.setRoiCenterMark(call, result: result)
            case "setBeepOnSuccessEnabled":
                self?.setBeepOnSuccessEnabled(call, result: result)
            case "setVibrateOnSuccessEnabled":
                self?.setVibrateOnSuccessEnabled(call, result: result)
            case "showLogMessages":
                self?.showLogMessages(call, result: result)
            case "setBarcodeTypeLengthRange":
                self?.setBarcodeTypeLengthRange(call, result: result)
            case "setEncodingCharacterSet":
                self?.setEncodingCharacterSet(call, result: result)
            case "setMatchFilter":
                self?.setMatchFilter(call, result: result)
            case "setReturnOnlyMatchedResults":
                self?.setReturnOnlyMatchedResults(call, result: result)
            case "setDecodingSpeed":
                self?.setDecodingSpeed(call, result: result)
            case "setFormattingType":
                self?.setFormattingType(call, result: result)
            case "startScanning":
                self?.startScanning(result)
            case "scanImage":
                self?.scanImage(call, result: result)
            case "setBarcodeTypeEnabled":
                self?.setBarcodeTypeEnabled(call, result: result)
            case "setMulticodeCachingEnabled":
                self?.setMulticodeCachingEnabled(call, result: result)
            case "setMulticodeCachingDuration":
                self?.setMulticodeCachingDuration(call, result: result)
            case "setBarcodeThumbnailOnResultEnabled":
                self?.setBarcodeThumbnailOnResultEnabled(call, result: result)
            case "setThresholdBetweenDuplicatesScans":
                self?.setThresholdBetweenDuplicatesScans(call, result: result)
            case "setResultConfirmationCount":
                self?.setResultConfirmationCount(call, result: result)
            case "setResultConfirmationTimeoutMs":
                self?.setResultConfirmationTimeoutMs(call, result: result)
            case "setResultConfirmationMinDurationMs":
                self?.setResultConfirmationMinDurationMs(call, result: result)
            case "setUpcEanDeblurEnabled":
                self?.setUpcEanDeblurEnabled(call, result: result)
            case "setMisshaped1DEnabled":
                self?.setMisshaped1DEnabled(call, result: result)
            case "setEnableVINRestrictions":
                self?.setEnableVINRestrictions(call, result: result)
            case "isFlashAvailable":
                self?.isFlashAvailable(result)
            case "isPreviewMirrored":
                self?.isPreviewMirrored(result)
            case "isCloseSessionOnResultEnabled":
                self?.isCloseSessionOnResultEnabled(result)
            case "isImageResultEnabled":
                self?.isImageResultEnabled(result)
            case "isLocationInImageResultEnabled":
                self?.isLocationInImageResultEnabled(result)
            case "isLocationInPreviewEnabled":
                self?.isLocationInPreviewEnabled(result)
            case "isPinchToZoomEnabled":
                self?.isPinchToZoomEnabled(result)
            case "isRegionOfInterestVisible":
                self?.isRegionOfInterestVisible(result)
            case "isBeepOnSuccessEnabled":
                self?.isBeepOnSuccessEnabled(result)
            case "isVibrateOnSuccessEnabled":
                self?.isVibrateOnSuccessEnabled(result)
            case "getVersion":
                self?.getVersion(result)
            case "getLibVersion":
                self?.getLibVersion(result)
            case "getLocationLineColorHex":
                self?.getLocationLineColorHex(result)
            case "getRoiLineColorHex":
                self?.getRoiLineColorHex(result)
            case "getRoiOverlayBackgroundColorHex":
                self?.getRoiOverlayBackgroundColorHex(result)
            case "getMaxZoomFactor":
                self?.getMaxZoomFactor(result)
            case "getCurrentZoomFactor":
                self?.getCurrentZoomFactor(result)
            case "getLocationLineWidth":
                self?.getLocationLineWidth(result)
            case "getRoiLineWidth":
                self?.getRoiLineWidth(result)
            case "getRegionOfInterest":
                self?.getRegionOfInterest(result)
            case "configureBarkoder":
                self?.configureBarkoder(call, result: result)
            case "isBarcodeTypeEnabled":
                self?.isBarcodeTypeEnabled(call, result: result)
            case "getBarcodeTypeLengthRange":
                self?.getBarcodeTypeLengthRange(call, result: result)
            case "getMsiChecksumType":
                self?.getMsiChecksumType(result)
            case "setMsiChecksumType":
                self?.setMsiChecksumType(call, result: result)
            case "getCode39ChecksumType":
                self?.getCode39ChecksumType(result)
            case "setCode39ChecksumType":
                self?.setCode39ChecksumType(call, result: result)
            case "getCode11ChecksumType":
                self?.getCode11ChecksumType(result)
            case "setCode11ChecksumType":
                self?.setCode11ChecksumType(call, result: result)
            case "getEncodingCharacterSet":
                self?.getEncodingCharacterSet(result)
            case "getMatchFilter":
                self?.getMatchFilter(result)
            case "getReturnOnlyMatchedResults":
                self?.getReturnOnlyMatchedResults(result)
            case "getDecodingSpeed":
                self?.getDecodingSpeed(result)
            case "getFormattingType":
                self?.getFormattingType(result)
            case "getThreadsLimit":
                self?.getThreadsLimit(result)
            case "getMulticodeCachingEnabled":
                self?.getMulticodeCachingEnabled(result)
            case "getMulticodeCachingDuration":
                self?.getMulticodeCachingDuration(result)
            case "isUpcEanDeblurEnabled":
                self?.isUpcEanDeblurEnabled(result)
            case "isMisshaped1DEnabled":
                self?.isMisshaped1DEnabled(result)
            case "isVINRestrictionsEnabled":
                self?.isVINRestrictionsEnabled(result)
            case "setMaximumResultsCount":
                self?.setMaximumResultsCount(call, result: result)
            case "getMaximumResultsCount":
                self?.getMaximumResultsCount(result)
            case "isBarcodeThumbnailOnResultEnabled":
                self?.isBarcodeThumbnailOnResultEnabled(result)
            case "getThresholdBetweenDuplicatesScans":
                self?.getThresholdBetweenDuplicatesScans(result)
            case "getResultConfirmationCount":
                self?.getResultConfirmationCount(result)
            case "getResultConfirmationTimeoutMs":
                self?.getResultConfirmationTimeoutMs(result)
            case "getResultConfirmationMinDurationMs":
                self?.getResultConfirmationMinDurationMs(result)
            case "getBarkoderResolution":
                self?.getBarkoderResolution(result)
            case "getRoiCenterMark":
                self?.getRoiCenterMark(result)
            case "setDatamatrixDpmModeEnabled":
                self?.setDatamatrixDpmModeEnabled(call, result: result)
            case "isDatamatrixDpmModeEnabled":
                self?.isDatamatrixDpmModeEnabled(result)
            case "setQrDpmModeEnabled":
                self?.setQrDpmModeEnabled(call, result: result)
            case "isQrDpmModeEnabled":
                self?.isQrDpmModeEnabled(result)
            case "setQrMultiPartMergeEnabled":
                self?.setQrMultiPartMergeEnabled(call, result: result)
            case "isQrMultiPartMergeEnabled":
                self?.isQrMultiPartMergeEnabled(result)
            case "setQrMicroDpmModeEnabled":
                self?.setQrMicroDpmModeEnabled(call, result: result)
            case "isQrMicroDpmModeEnabled":
                self?.isQrMicroDpmModeEnabled(result)
            case "setEnableMisshaped1DEnabled":
                self?.setEnableMisshaped1DEnabled(call, result: result)
            case "setIdDocumentMasterChecksumEnabled":
                self?.setIdDocumentMasterChecksumEnabled(call, result: result)
            case "isIdDocumentMasterChecksumEnabled":
                self?.isIdDocumentMasterChecksumEnabled(result)
            case "setUPCEexpandToUPCA":
                self?.setUPCEexpandToUPCA(call, result: result)
            case "setUPCE1expandToUPCA":
                self?.setUPCE1expandToUPCA(call, result: result)
            case "setCustomOption":
                self?.setCustomOption(call, result: result)
            case "setScanningIndicatorColor":
                self?.setScanningIndicatorColor(call, result: result)
            case "getScanningIndicatorColorHex":
                self?.getScanningIndicatorColorHex(result)
            case "setScanningIndicatorWidth":
                self?.setScanningIndicatorWidth(call, result: result)
            case "getScanningIndicatorWidth":
                self?.getScanningIndicatorWidth(result)
            case "setScanningIndicatorAnimation":
                self?.setScanningIndicatorAnimation(call, result: result)
            case "getScanningIndicatorAnimation":
                self?.getScanningIndicatorAnimation(result)
            case "setScanningIndicatorAlwaysVisible":
                self?.setScanningIndicatorAlwaysVisible(call, result: result)
            case "isScanningIndicatorAlwaysVisible":
                self?.isScanningIndicatorAlwaysVisible(result)
            case "setDynamicExposure":
                self?.setDynamicExposure(call, result: result)
            case "setExposureCompensationSequence":
                self?.setExposureCompensationSequence(call, result: result)
            case "setCentricFocusAndExposure":
                self?.setCentricFocusAndExposure(call, result: result)
            case "setEnableComposite":
                self?.setEnableComposite(call, result: result)
            case "setVideoStabilization":
                self?.setVideoStabilization(call, result: result)
            case "setCamera":
                self?.setCamera(call, result: result)
            case "setShowDuplicatesLocations":
                self?.setShowDuplicatesLocations(call, result: result)
            case "setARMode":
                self?.setARMode(call, result: result)
            case "setARResultDisappearanceDelayMs":
                self?.setARResultDisappearanceDelayMs(call, result: result)
            case "setARLocationTransitionSpeed":
                self?.setARLocationTransitionSpeed(call, result: result)
            case "setAROverlayRefresh":
                self?.setAROverlayRefresh(call, result: result)
            case "setARSelectedLocationColor":
                self?.setARSelectedLocationColor(call, result: result)
            case "setARNonSelectedLocationColor":
                self?.setARNonSelectedLocationColor(call, result: result)
            case "setARSelectedLocationLineWidth":
                self?.setARSelectedLocationLineWidth(call, result: result)
            case "setARNonSelectedLocationLineWidth":
                self?.setARNonSelectedLocationLineWidth(call, result: result)
            case "setARLocationType":
                self?.setARLocationType(call, result: result)
            case "setARDoubleTapToFreezeEnabled":
                self?.setARDoubleTapToFreezeEnabled(call, result: result)
            case "setARImageResultEnabled":
                self?.setARImageResultEnabled(call, result: result)
            case "setARBarcodeThumbnailOnResultEnabled":
                self?.setARBarcodeThumbnailOnResultEnabled(call, result: result)
            case "setARHeaderHeight":
                self?.setARHeaderHeight(call, result: result)
            case "setARHeaderShowMode":
                self?.setARHeaderShowMode(call, result: result)
            case "setARHeaderMaxTextHeight":
                self?.setARHeaderMaxTextHeight(call, result: result)
            case "setARHeaderMinTextHeight":
                self?.setARHeaderMinTextHeight(call, result: result)
            case "setARHeaderTextColorSelected":
                self?.setARHeaderTextColorSelected(call, result: result)
            case "setARHeaderTextColorNonSelected":
                self?.setARHeaderTextColorNonSelected(call, result: result)
            case "setARHeaderHorizontalTextMargin":
                self?.setARHeaderHorizontalTextMargin(call, result: result)
            case "setARHeaderVerticalTextMargin":
                self?.setARHeaderVerticalTextMargin(call, result: result)
            case "setARHeaderTextFormat":
                self?.setARHeaderTextFormat(call, result: result)
            case "setARResultLimit":
                self?.setARResultLimit(call, result: result)
            case "setARContinueScanningOnLimit":
                self?.setARContinueScanningOnLimit(call, result: result)
            case "setAREmitResultsAtSessionEndOnly":
                self?.setAREmitResultsAtSessionEndOnly(call, result: result)
            case "setARReturnOnlyMatchedResults":
                self?.setARReturnOnlyMatchedResults(call, result: result)
            case "setARDisplayOnlyMatchedResults":
                self?.setARDisplayOnlyMatchedResults(call, result: result)
            case "getShowDuplicatesLocations":
                self?.getShowDuplicatesLocations(result)
            case "getARMode":
                self?.getARMode(result)
            case "getARResultDisappearanceDelayMs":
                self?.getARResultDisappearanceDelayMs(result)
            case "getARLocationTransitionSpeed":
                self?.getARLocationTransitionSpeed(result)
            case "getAROverlayRefresh":
                self?.getAROverlayRefresh(result)
            case "getARSelectedLocationColor":
                self?.getARSelectedLocationColor(result)
            case "getARNonSelectedLocationColor":
                self?.getARNonSelectedLocationColor(result)
            case "getARSelectedLocationLineWidth":
                self?.getARSelectedLocationLineWidth(result)
            case "getARNonSelectedLocationLineWidth":
                self?.getARNonSelectedLocationLineWidth(result)
            case "getARLocationType":
                self?.getARLocationType(result)
            case "isARDoubleTapToFreezeEnabled":
                self?.isARDoubleTapToFreezeEnabled(result)
            case "isARImageResultEnabled":
                self?.isARImageResultEnabled(result)
            case "isARBarcodeThumbnailOnResultEnabled":
                self?.isARBarcodeThumbnailOnResultEnabled(result)
            case "getARHeaderHeight":
                self?.getARHeaderHeight(result)
            case "getARHeaderShowMode":
                self?.getARHeaderShowMode(result)
            case "getARHeaderMaxTextHeight":
                self?.getARHeaderMaxTextHeight(result)
            case "getARHeaderMinTextHeight":
                self?.getARHeaderMinTextHeight(result)
            case "getARHeaderTextColorSelected":
                self?.getARHeaderTextColorSelected(result)
            case "getARHeaderTextColorNonSelected":
                self?.getARHeaderTextColorNonSelected(result)
            case "getARHeaderHorizontalTextMargin":
                self?.getARHeaderHorizontalTextMargin(result)
            case "getARHeaderVerticalTextMargin":
                self?.getARHeaderVerticalTextMargin(result)
            case "getARHeaderTextFormat":
                self?.getARHeaderTextFormat(result)
            case "getARResultLimit":
                self?.getARResultLimit(result)
            case "getARContinueScanningOnLimit":
                self?.getARContinueScanningOnLimit(result)
            case "getAREmitResultsAtSessionEndOnly":
                self?.getAREmitResultsAtSessionEndOnly(result)
            case "getARReturnOnlyMatchedResults":
                self?.getARReturnOnlyMatchedResults(result)
            case "getARDisplayOnlyMatchedResults":
                self?.getARDisplayOnlyMatchedResults(result)
            case "configureCloseButton":
                self?.configureCloseButton(call, result: result)
            case "configureFlashButton":
                self?.configureFlashButton(call, result: result)
            case "configureZoomButton":
                self?.configureZoomButton(call, result: result)
            case "selectVisibleBarcodes":
                self?.selectVisibleBarcodes(result)
            case "resetARCache":
                self?.resetARCache(result)
            case "setPowerSavingMode":
                self?.setPowerSavingMode(call, result: result)
            case "getPowerSavingMode":
                self?.getPowerSavingMode(result)
            case "getDeviceId":
                self?.getDeviceId(result)
            case "setLocationCornerRadius":
                self?.setLocationCornerRadius(call, result: result)
            case "getLocationCornerRadius":
                self?.getLocationCornerRadius(result)
            case "setShowFrameCandidates":
                self?.setShowFrameCandidates(call, result: result)
            case "getShowFrameCandidates":
                self?.getShowFrameCandidates(result)
            case "setAutoBoostEnabled":
                self?.setAutoBoostEnabled(call, result: result)
            case "isAutoBoostEnabled":
                self?.isAutoBoostEnabled(result)
            case "setResultConfirmationResetOnNewBarcodeMs":
                self?.setResultConfirmationResetOnNewBarcodeMs(call, result: result)
            case "getResultConfirmationResetOnNewBarcodeMs":
                self?.getResultConfirmationResetOnNewBarcodeMs(result)
            case "setScanLayout":
                self?.setScanLayout(call, result: result)
            case "getScanLayout":
                self?.getScanLayout(result)
            case "setARUseGyroscope":
                self?.setARUseGyroscope(call, result: result)
            case "getARUseGyroscope":
                self?.getARUseGyroscope(result)
            case "setARHideOutsideScanArea":
                self?.setARHideOutsideScanArea(call, result: result)
            case "getARHideOutsideScanArea":
                self?.getARHideOutsideScanArea(result)
            case "setARCornerRadius":
                self?.setARCornerRadius(call, result: result)
            case "getARCornerRadius":
                self?.getARCornerRadius(result)
            case "setARScanLayoutAutoAccept":
                self?.setARScanLayoutAutoAccept(call, result: result)
            case "getARScanLayoutAutoAccept":
                self?.getARScanLayoutAutoAccept(result)
            case "setARScanLayoutTextInside":
                self?.setARScanLayoutTextInside(call, result: result)
            case "getARScanLayoutTextInside":
                self?.getARScanLayoutTextInside(result)
            case "setARLocationTransitionAcceleration":
                self?.setARLocationTransitionAcceleration(call, result: result)
            case "getARLocationTransitionAcceleration":
                self?.getARLocationTransitionAcceleration(result)
            case "setARLocationTransitionDeceleration":
                self?.setARLocationTransitionDeceleration(call, result: result)
            case "getARLocationTransitionDeceleration":
                self?.getARLocationTransitionDeceleration(result)
            case "setARAppearDurationMs":
                self?.setARAppearDurationMs(call, result: result)
            case "getARAppearDurationMs":
                self?.getARAppearDurationMs(result)
            case "setARAppearStartPercent":
                self?.setARAppearStartPercent(call, result: result)
            case "getARAppearStartPercent":
                self?.getARAppearStartPercent(result)
            case "setARAppearCurve":
                self?.setARAppearCurve(call, result: result)
            case "getARAppearCurve":
                self?.getARAppearCurve(result)
            case "setARRevealMaxSpeedPercent":
                self?.setARRevealMaxSpeedPercent(call, result: result)
            case "getARRevealMaxSpeedPercent":
                self?.getARRevealMaxSpeedPercent(result)
            case "setARGlideMaxJump":
                self?.setARGlideMaxJump(call, result: result)
            case "getARGlideMaxJump":
                self?.getARGlideMaxJump(result)
            case "setARSkipTrackedRegions":
                self?.setARSkipTrackedRegions(call, result: result)
            case "getARSkipTrackedRegions":
                self?.getARSkipTrackedRegions(result)
            case "setARSkipRefreshMs":
                self?.setARSkipRefreshMs(call, result: result)
            case "getARSkipRefreshMs":
                self?.getARSkipRefreshMs(result)
            case "setARSkipMaxResults":
                self?.setARSkipMaxResults(call, result: result)
            case "getARSkipMaxResults":
                self?.getARSkipMaxResults(result)
            case "setARSkipMaxSpeedPercent":
                self?.setARSkipMaxSpeedPercent(call, result: result)
            case "getARSkipMaxSpeedPercent":
                self?.getARSkipMaxSpeedPercent(result)
            case "setARSkipLookWhileMoving":
                self?.setARSkipLookWhileMoving(call, result: result)
            case "getARSkipLookWhileMoving":
                self?.getARSkipLookWhileMoving(result)
            case "setARShowSkippedShade":
                self?.setARShowSkippedShade(call, result: result)
            case "getARShowSkippedShade":
                self?.getARShowSkippedShade(result)
            case "setARPredictionMaxMs":
                self?.setARPredictionMaxMs(call, result: result)
            case "getARPredictionMaxMs":
                self?.getARPredictionMaxMs(result)
            case "setARDecodingTimeoutMs":
                self?.setARDecodingTimeoutMs(call, result: result)
            case "getARDecodingTimeoutMs":
                self?.getARDecodingTimeoutMs(result)
            case "setQrEffort":
                self?.setQrEffort(call, result: result)
            case "getQrEffort":
                self?.getQrEffort(result)
            case "setQrSmartGrid":
                self?.setQrSmartGrid(call, result: result)
            case "getQrSmartGrid":
                self?.getQrSmartGrid(result)
            case "setQrDeblur":
                self?.setQrDeblur(call, result: result)
            case "getQrDeblur":
                self?.getQrDeblur(result)
            case "setDatamatrixEffort":
                self?.setDatamatrixEffort(call, result: result)
            case "getDatamatrixEffort":
                self?.getDatamatrixEffort(result)
            case "setDatamatrixSmartGrid":
                self?.setDatamatrixSmartGrid(call, result: result)
            case "getDatamatrixSmartGrid":
                self?.getDatamatrixSmartGrid(result)
            case "setDatamatrixDeblur":
                self?.setDatamatrixDeblur(call, result: result)
            case "getDatamatrixDeblur":
                self?.getDatamatrixDeblur(result)
            case "setPdf417Effort":
                self?.setPdf417Effort(call, result: result)
            case "getPdf417Effort":
                self?.getPdf417Effort(result)
            case "setPdf417Deblur":
                self?.setPdf417Deblur(call, result: result)
            case "getPdf417Deblur":
                self?.getPdf417Deblur(result)
            case "setAztecSmartGrid":
                self?.setAztecSmartGrid(call, result: result)
            case "getAztecSmartGrid":
                self?.getAztecSmartGrid(result)
            case "setAztecDeblur":
                self?.setAztecDeblur(call, result: result)
            case "getAztecDeblur":
                self?.getAztecDeblur(result)
            case "setCode128Deblur":
                self?.setCode128Deblur(call, result: result)
            case "getCode128Deblur":
                self?.getCode128Deblur(result)
            case "setDecodingTimeoutMs":
                self?.setDecodingTimeoutMs(call, result: result)
            case "getDecodingTimeoutMs":
                self?.getDecodingTimeoutMs(result)
            case "checkScanLayout":
                self?.checkScanLayout(call, result: result)
            case "resetScanLayout":
                self?.resetScanLayout(result)
            case "acceptScanLayout":
                self?.acceptScanLayout(result)
            case "configureScanLayoutButtons":
                self?.configureScanLayoutButtons(call, result: result)
            case "setRoiExposureMetering":
                self?.setRoiExposureMetering(call, result: result)
            case "setOcrTextLanguages":
                self?.setOcrTextLanguages(call, result: result)
            case "getOcrTextLanguages":
                self?.getOcrTextLanguages(result)
            case "getAvailableTextLanguages":
                self?.getAvailableTextLanguages(result)
            case "addMLModelFile":
                self?.addMLModelFile(call, result: result)
            case "addMLModelData":
                self?.addMLModelData(call, result: result)
            case "addMLModelFolder":
                self?.addMLModelFolder(call, result: result)
            case "setMLModel":
                self?.setMLModel(call, result: result)
            case "setMLModelByName":
                self?.setMLModelByName(call, result: result)
            case "getMLModelCount":
                self?.getMLModelCount(call, result: result)
            case "getMLModelInfo":
                self?.getMLModelInfo(call, result: result)
            case "getMLModel":
                self?.getMLModel(call, result: result)
            case "setBarcodeTypeDecodingMethod":
                self?.setBarcodeTypeDecodingMethod(call, result: result)
            case "getBarcodeTypeDecodingMethod":
                self?.getBarcodeTypeDecodingMethod(call, result: result)
            case "setCustomOptionString":
                self?.setCustomOptionString(call, result: result)
            case "getCustomOptionString":
                self?.getCustomOptionString(call, result: result)
            case "setGlobalOption":
                self?.setGlobalOption(call, result: result)
            case "getGlobalOption":
                self?.getGlobalOption(call, result: result)
            case "addMLModelAsset":
                self?.addMLModelAsset(call, result: result)
            case "addMLModelAssets":
                self?.addMLModelAssets(call, result: result)
            default:
                break
            }
        }
    }
    
}

extension BarkoderPlatformView: FlutterStreamHandler {
    
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        scanningResultsEventSink = events
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        // NO-OP
        return nil
    }

}

extension BarkoderPlatformView {
    
    private func createBarkoderConfig(_ args: Any?) {
        // In order to perform scanning, config property need to be set before
        // If license key is not valid you will receive results with asterisks inside
        if let arguments = args as? [String: Any],
           let licenseKey = arguments["licenseKey"] as? String {
            barkoderView.config = BarkoderConfig(licenseKey: licenseKey) { licenseResult in
                print("License Info: \(Config.getLicenseInfo())")
            }
        }
    }
    
}

extension BarkoderPlatformView: BarkoderResultDelegate {
    public func scanningFinished(_ decoderResults: [DecoderResult], thumbnails: [UIImage]?, image: UIImage?) {
        let barkoderResultsToJsonString = Util.barkoderResultsToJsonString(decoderResults, thumbnails: thumbnails, image: image)
        scanningResultsEventSink?(barkoderResultsToJsonString)
    }

}

// Answers one scanImage call through its own reply, so the image result never reaches
// startScanning's results stream (BarkoderHelper keeps it alive until it answers)
private class ImageScanResultDelegate: NSObject, BarkoderResultDelegate {

    private let result: FlutterResult

    init(result: @escaping FlutterResult) {
        self.result = result
    }

    func scanningFinished(_ decoderResults: [DecoderResult], thumbnails: [UIImage]?, image: UIImage?) {
        result(Util.barkoderResultsToJsonString(decoderResults, thumbnails: thumbnails, image: image))
    }

}

// MARK: - Setters

extension BarkoderPlatformView {
    
    private func setZoomFactor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let zoomFactor = call.arguments as? Float else {
            return
        }

        barkoderView.setZoomFactor(zoomFactor)
        
        result(nil)
    }
    
    private func setFlashEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }

        barkoderView.setFlash(enabled)
        
        result(nil)
    }
    
    private func startCamera(_ result: @escaping FlutterResult) {
        barkoderView.startCamera()
        
        result(nil)
    }
    
    private func stopScanning(_ result: @escaping FlutterResult) {
        barkoderView.stopScanning()
        
        result(nil)
    }
    
    private func pauseScanning(_ result: @escaping FlutterResult) {
        barkoderView.pauseScanning()
        
        result(nil)
    }
    
    private func freezeScanning(_ result: @escaping FlutterResult) {
        barkoderView.freezeScanning()
        
        result(nil)
    }
    
    private func unfreezeScanning(_ result: @escaping FlutterResult) {
        barkoderView.unfreezeScanning()
        
        result(nil)
    }
    
    private func captureImage(_ result: @escaping FlutterResult) {
        barkoderView.captureImage()
        
        result(nil)
    }
    
    private func setLocationLineColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hexColor = call.arguments as? String else {
            return
        }
        
        barkoderView.config?.locationLineColor = UIColor(hexString: hexColor, result: result)
        
        result(nil)
    }
    
    private func setLocationLineWidth(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let lineWidth = call.arguments as? Float else {
            return
        }

        barkoderView.config?.locationLineWidth = lineWidth
        
        result(nil)
    }
    
    private func setRoiLineColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hexColor = call.arguments as? String else {
            return
        }

        barkoderView.config?.roiLineColor = UIColor(hexString: hexColor, result: result)
        
        result(nil)
    }
    
    private func setRoiLineWidth(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let lineWidth = call.arguments as? Float else {
            return
        }

        barkoderView.config?.roiLineWidth = lineWidth
        
        result(nil)
    }
    
    private func setRoiOverlayBackgroundColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hexColor = call.arguments as? String else {
            return
        }

        barkoderView.config?.roiOverlayBackgroundColor = UIColor(hexString: hexColor, result: result)
        
        result(nil)
    }
    
    private func setCloseSessionOnResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }

        barkoderView.config?.closeSessionOnResultEnabled = enabled
        
        result(nil)
    }
    
    private func setImageResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }

        barkoderView.config?.imageResultEnabled = enabled
        
        result(nil)
    }
    
    private func setLocationInImageResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }

        barkoderView.config?.locationInImageResultEnabled = enabled
        
        result(nil)
    }
    
    private func setRegionOfInterest(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
            let left = arguments["left"] as? CGFloat,
            let width = arguments["width"] as? CGFloat,
            let top = arguments["top"] as? CGFloat,
            let height = arguments["height"] as? CGFloat
        else {
            return
        }
        
        let roi = CGRect(
            x: left,
            y: top,
            width: width,
            height: height
        )
        
        do {
            try barkoderView.config?.setRegionOfInterest(roi)

            result(nil)
        } catch {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.ROI_NOT_SET.errorCode,
                    message: BarkoderFlutterErrors.ROI_NOT_SET.errorMessage,
                    details: nil
                )
            )
        }
    }
    
    private func setThreadsLimit(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let threadsLimit = call.arguments as? Int else {
            return
        }
        
        do {
            try barkoderView.config?.setThreadsLimit(threadsLimit)
            result(nil)
        } catch {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.THREADS_LIMIT_NOT_SET.errorCode,
                    message: BarkoderFlutterErrors.THREADS_LIMIT_NOT_SET.errorMessage,
                    details: nil
                )
            )
        }
    }
    
    private func setLocationInPreviewEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.locationInPreviewEnabled = enabled
        
        result(nil)
    }
    
    private func setPinchToZoomEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.pinchToZoomEnabled = enabled
        
        result(nil)
    }
    
    private func setRegionOfInterestVisible(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.regionOfInterestVisible = enabled
        
        result(nil)
    }

    private func setBarkoderResolution(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int else {
            return
        }

        if let barkoderResolution = BarkoderView.BarkoderResolution.init(rawValue: index) {
            barkoderView.config?.barkoderResolution = barkoderResolution
            
            result(nil)
        } else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.INVALID_RESOLUTION.errorCode,
                    message: BarkoderFlutterErrors.INVALID_RESOLUTION.errorMessage,
                    details: nil
                )
            )
        }
    }

    private func setRoiCenterMark(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int else {
            return
        }

        guard let roiCenterMark = BarkoderView.BarkoderRoiCenterMark(rawValue: index) else {
            return
        }
        self.barkoderView.config?.roiCenterMark = roiCenterMark

        result(nil)
    }

    private func setPreviewMirrored(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let mirrored = call.arguments as? Bool else {
            return
        }

        barkoderView.previewMirrored = mirrored

        result(nil)
    }
    
    private func setBeepOnSuccessEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.beepOnSuccessEnabled = enabled
        
        result(nil)
    }
    
    private func setVibrateOnSuccessEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.vibrateOnSuccessEnabled = enabled
        
        result(nil)
    }
    
    private func showLogMessages(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let show = call.arguments as? Bool else {
            return
        }
        
        // TODO: - Logic about log messages
        
        result(nil)
    }
    
    private func setBarcodeTypeLengthRange(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let typeRawValue = arguments["type"] as? UInt32,
              let min = arguments["min"] as? UInt32,
              let max = arguments["max"] as? UInt32
        else {
            return
        }
        
        guard let decoderConfig = barkoderView.config?.decoderConfig else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARKODER_VIEW_DESTROYED.errorCode,
                    message: BarkoderFlutterErrors.BARKODER_VIEW_DESTROYED.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        // The range is set on the view's decoder config, so it applies to scanning
        let specificConfig: SpecificConfig
        switch DecoderType(rawValue: typeRawValue) {
        case Code128:
            specificConfig = decoderConfig.code128
        case Code93:
            specificConfig = decoderConfig.code93
        case Code39:
            specificConfig = decoderConfig.code39
        case Code11:
            specificConfig = decoderConfig.code11
        case Msi:
            specificConfig = decoderConfig.msi
        case Codabar:
            specificConfig = decoderConfig.codabar
        case Pharmacode:
            specificConfig = decoderConfig.pharmacode
        case PharmacodeTwoTrack:
            specificConfig = decoderConfig.pharmacodeTwoTrack
        default:
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        if specificConfig.setLengthRangeWithMinimum(Int32(min), maximum: Int32(max)) == 0 {
            result(nil)
        } else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.LENGTH_RANGE_NOT_VALID.errorCode,
                    message: BarkoderFlutterErrors.LENGTH_RANGE_NOT_VALID.errorMessage,
                    details: nil
                )
            )
        }
    }
    
    private func setEncodingCharacterSet(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let characterSet = call.arguments as? String else {
            return
        }

        barkoderView.config?.decoderConfig?.encodingCharacterSet = characterSet
        
        result(nil)
    }

    private func setMatchFilter(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let matchFilter = call.arguments as? String else { return }

        barkoderView.config?.decoderConfig?.matchFilter = matchFilter

        result(nil)
    }

    private func setReturnOnlyMatchedResults(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else { return }

        barkoderView.config?.decoderConfig?.returnOnlyMatchedResults = value

        result(nil)
    }
    
    private func setDecodingSpeed(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int else {
            return
        }

        barkoderView.config?.decoderConfig?.decodingSpeed = DecodingSpeed.init(UInt32(index))
        
        result(nil)
    }
    
    private func setFormattingType(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int else {
            return
        }

        barkoderView.config?.decoderConfig?.formatting = Formatting.init(UInt32(index))
        
        result(nil)
    }
    
    private func startScanning(_ result: @escaping FlutterResult) {
        try? barkoderView.startScanning(self)
        
        result(nil)
    }
    
    private func configureBarkoder(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let barkoderConfigAsJsonString = call.arguments as? String,
            let barkoderConfig = barkoderView.config else {
            return
        }
        
        let barkoderJsonData: Data
        
        // Converting from String -> Data
        // Converting from Data -> Dictionary
        // Changing values for colors from hexes to decimal values
        // Converting from Dictionary -> Data with utf8 encoding
        do {
            let barkoderConfigAsData = Data(barkoderConfigAsJsonString.utf8)
            
            var barkoderConfigAsDictionary = try JSONSerialization.jsonObject(with: barkoderConfigAsData, options: []) as? [String: Any]
            
            if let colorHexCode = barkoderConfigAsDictionary?["roiLineColor"] as? String {
                barkoderConfigAsDictionary?["roiLineColor"] = Util.parseColor(hexColor: colorHexCode)
            }
            
            if let colorHexCode = barkoderConfigAsDictionary?["locationLineColor"] as? String {
                barkoderConfigAsDictionary?["locationLineColor"] = Util.parseColor(hexColor: colorHexCode)
            }

            if let colorHexCode = barkoderConfigAsDictionary?["roiOverlayBackgroundColor"] as? String {
                barkoderConfigAsDictionary?["roiOverlayBackgroundColor"] = Util.parseColor(hexColor: colorHexCode)
            }
            
            if let colorHexCode = barkoderConfigAsDictionary?["scanningIndicatorColor"] as? String {
                barkoderConfigAsDictionary?["scanningIndicatorColor"] = Util.parseColor(hexColor: colorHexCode)
            }
            
            if let colorHexCode = barkoderConfigAsDictionary?["selectedLocationColor"] as? String {
                barkoderConfigAsDictionary?["selectedLocationColor"] = Util.parseColor(hexColor: colorHexCode)
            }

            if let colorHexCode = barkoderConfigAsDictionary?["nonSelectedLocationColor"] as? String {
                barkoderConfigAsDictionary?["nonSelectedLocationColor"] = Util.parseColor(hexColor: colorHexCode)
            }

            if let colorHexCode = barkoderConfigAsDictionary?["headerTextColorSelected"] as? String {
                barkoderConfigAsDictionary?["headerTextColorSelected"] = Util.parseColor(hexColor: colorHexCode)
            }

            if let colorHexCode = barkoderConfigAsDictionary?["headerTextColorNonSelected"] as? String {
                barkoderConfigAsDictionary?["headerTextColorNonSelected"] = Util.parseColor(hexColor: colorHexCode)
            }
            
            let jsonData = try JSONSerialization.data(withJSONObject: barkoderConfigAsDictionary as Any, options: .prettyPrinted)
            
            let convertedBarkoderConfigAsString = String(data: jsonData, encoding: .utf8) ?? ""
            
            barkoderJsonData = Data(convertedBarkoderConfigAsString.utf8)
        } catch {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorCode,
                    message: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorMessage,
                    details: error.localizedDescription
                )
            )
            return
        }
        
        BarkoderHelper.applyConfigSettingsFromJson(
            barkoderConfig,
            jsonData: barkoderJsonData
        ) { [weak self] config, error in
                if let error = error {
                    result(
                        FlutterError(
                            code: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorCode,
                            message: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorMessage,
                            details: error.localizedDescription
                        )
                    )
                } else {
                    self?.barkoderView.config = config
                    result(nil)
                }
            }
    }

    private func setCode11ChecksumType(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? UInt32 else {
            return
        }

        barkoderView.config?.decoderConfig?.code11.checksum = .init(index)
        
        result(nil)
    }
    
    private func setMsiChecksumType(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? UInt32 else {
            return
        }

        barkoderView.config?.decoderConfig?.msi.checksum = .init(index)
        
        result(nil)
    }
    
    private func setCode39ChecksumType(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? UInt32 else {
            return
        }

        barkoderView.config?.decoderConfig?.code39.checksum = .init(index)
        
        result(nil)
    }
    
    private func setBarcodeTypeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if let arguments = call.arguments as? [String: Any] {
            if let enabled = arguments["enabled"] as? Bool,
               let typeRawValue = arguments["type"] as? UInt32 {
                guard let decoderConfig = barkoderView.config?.decoderConfig else { return }
                                
                guard let specificConfig = SpecificConfig(decoderType: .init(rawValue: typeRawValue)) else {
                    result(
                        FlutterError(
                            code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                            message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                            details: nil
                        )
                    )
                    return
                }
                
                switch specificConfig.decoderType() {
                case Aztec:
                    decoderConfig.aztec.enabled = enabled
                case AztecCompact:
                    decoderConfig.aztecCompact.enabled = enabled
                case QR:
                    decoderConfig.qr.enabled = enabled
                case QRMicro:
                    decoderConfig.qrMicro.enabled = enabled
                case Code128:
                    decoderConfig.code128.enabled = enabled
                case Code93:
                    decoderConfig.code93.enabled = enabled
                case Code39:
                    decoderConfig.code39.enabled = enabled
                case Codabar:
                    decoderConfig.codabar.enabled = enabled
                case Code11:
                    decoderConfig.code11.enabled = enabled
                case Msi:
                    decoderConfig.msi.enabled = enabled
                case UpcA:
                    decoderConfig.upcA.enabled = enabled
                case UpcE:
                    decoderConfig.upcE.enabled = enabled
                case UpcE1:
                    decoderConfig.upcE1.enabled = enabled
                case Ean13:
                    decoderConfig.ean13.enabled = enabled
                case Ean8:
                    decoderConfig.ean8.enabled = enabled
                case PDF417:
                    decoderConfig.pdf417.enabled = enabled
                case PDF417Micro:
                    decoderConfig.pdf417Micro.enabled = enabled
                case Datamatrix:
                    decoderConfig.datamatrix.enabled = enabled
                case Code25:
                    decoderConfig.code25.enabled = enabled
                case Interleaved25:
                    decoderConfig.interleaved25.enabled = enabled
                case ITF14:
                    decoderConfig.itf14.enabled = enabled
                case IATA25:
                    decoderConfig.iata25.enabled = enabled
                case Matrix25:
                    decoderConfig.matrix25.enabled = enabled
                case Datalogic25:
                    decoderConfig.datalogic25.enabled = enabled
                case COOP25:
                    decoderConfig.coop25.enabled = enabled
                case Code32:
                    decoderConfig.code32.enabled = enabled
                case Telepen:
                    decoderConfig.telepen.enabled = enabled
                case Dotcode:
                    decoderConfig.dotcode.enabled = enabled
                case IDDocument:
                    decoderConfig.idDocument.enabled = enabled
                case Databar14:
                    decoderConfig.databar14.enabled = enabled
                case DatabarLimited:
                    decoderConfig.databarLimited.enabled = enabled
                case DatabarExpanded:
                    decoderConfig.databarExpanded.enabled = enabled
                case PostalIMB:
                    decoderConfig.postalIMB.enabled = enabled
                case Postnet:
                    decoderConfig.postnet.enabled = enabled
                case Planet:
                    decoderConfig.planet.enabled = enabled
                case AustralianPost:
                    decoderConfig.australianPost.enabled = enabled
                case RoyalMail:
                    decoderConfig.royalMail.enabled = enabled
                case KIX:
                    decoderConfig.kix.enabled = enabled
                case JapanesePost:
                    decoderConfig.japanesePost.enabled = enabled
                case MaxiCode:
                    decoderConfig.maxiCode.enabled = enabled
                case OCRText:
                    decoderConfig.ocrText.enabled = enabled
                case RMQR:
                    decoderConfig.rmqr.enabled = enabled
                case Pharmacode:
                    decoderConfig.pharmacode.enabled = enabled
                case PharmacodeTwoTrack:
                    decoderConfig.pharmacodeTwoTrack.enabled = enabled
                case UPU4State:
                    decoderConfig.upu4State.enabled = enabled
                case CanadaPost:
                    decoderConfig.canadaPost.enabled = enabled
                case HanXin:
                    decoderConfig.hanXin.enabled = enabled
                case Mailmark:
                    decoderConfig.mailmark.enabled = enabled
                case CEPNet:
                    decoderConfig.cepnet.enabled = enabled
                default:
                    result(
                        FlutterError(
                            code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                            message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                            details: nil
                        )
                    )
                }
                
                result(nil)
            }
            
        }
    }
    
    private func setMulticodeCachingEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let multicodeCachingEnabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.setMulticodeCachingEnabled(multicodeCachingEnabled)
        
        result(nil)
    }
    
    private func setMulticodeCachingDuration(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let multicodeCachingDuration = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.setMulticodeCachingDuration(multicodeCachingDuration)
    }

    private func setMaximumResultsCount(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? UInt32 else {
            return
        }

        barkoderView.config?.decoderConfig?.maximumResultsCount = Int32(index)
        
        result(nil)
    }
    
    private func setBarcodeThumbnailOnResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.barcodeThumbnailOnResult = enabled
    }
    
    private func setThresholdBetweenDuplicatesScans(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let thresholdBetweenDuplicatesScans = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.thresholdBetweenDuplicatesScans = thresholdBetweenDuplicatesScans

        result(nil)
    }
    
    private func setResultConfirmationCount(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let resultConfirmationCount = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.resultConfirmationCount = resultConfirmationCount

        result(nil)
    }
    
    private func setResultConfirmationTimeoutMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let resultConfirmationTimeoutMs = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.resultConfirmationTimeoutMs = resultConfirmationTimeoutMs

        result(nil)
    }
    
    private func setResultConfirmationMinDurationMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let resultConfirmationMinDurationMs = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.resultConfirmationMinDurationMs = resultConfirmationMinDurationMs

        result(nil)
    }
    
    private func setUpcEanDeblurEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.upcEanDeblur = enabled
    }
    
    private func setMisshaped1DEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.enableMisshaped1D = enabled
        
        result(nil)
    }
    
    private func setEnableVINRestrictions(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.enableVINRestrictions = enabled
        
        result(nil)
    }

    private func setDatamatrixDpmModeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.datamatrix.dpmMode = enabled ? 1 : 0
        
        result(nil)
    }
    
    private func setQrDpmModeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.qr.dpmMode = enabled ? 1 : 0
        
        result(nil)
    }
    
    private func setQrMultiPartMergeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.qr.multiPartMerge = enabled
        
        result(nil)
    }
    
    private func setQrMicroDpmModeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.qrMicro.dpmMode = enabled ? 1 : 0
        
        result(nil)
    }

    private func setEnableMisshaped1DEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.enableMisshaped1D = enabled
        
        result(nil)
    }
    
    private func setIdDocumentMasterChecksumEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.idDocument.masterChecksum = StandardChecksum(rawValue: enabled == true ? 1 : 0)
        
        result(nil)
    }
    
    private func scanImage(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        
        guard let base64Image = call.arguments as? String else {
            return
        }
        
        guard let imageData = Data(base64Encoded: base64Image, options: .ignoreUnknownCharacters) else {
            return
        }
        
        guard let image = UIImage(data: imageData) else {
            return
        }
        
        guard let config = barkoderView.config else { return }

        BarkoderHelper.scanImage(image, bkdConfig: config, resultDelegate: ImageScanResultDelegate(result: result))
    }
    
    private func setUPCEexpandToUPCA(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.upcE.expandToUPCA = enabled
        
        result(nil)
    }
    
    private func setUPCE1expandToUPCA(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.decoderConfig?.upcE1.expandToUPCA = enabled
        
        result(nil)
    }
    
    private func setCustomOption(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let option = arguments["option"] as? String,
              let value = arguments["value"] as? Int else {
            return
        }
        
        barkoderView.config?.decoderConfig?.setcustomOption(option, value: Int32(value))
        
        result(nil)
    }
    
    private func setScanningIndicatorColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hexColor = call.arguments as? String else {
            return
        }
        
        barkoderView.config?.scanningIndicatorColor = UIColor(hexString: hexColor, result: result)
        
        result(nil)
    }
    
    private func setScanningIndicatorWidth(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let width = call.arguments as? Float else {
            return
        }
        
        barkoderView.config?.scanningIndicatorWidth = width
        
        result(nil)
    }
    
    private func setScanningIndicatorAnimation(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let animation = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.scanningIndicatorAnimation = animation
        
        result(nil)
    }
    
    private func setScanningIndicatorAlwaysVisible(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let visible = call.arguments as? Bool else {
            return
        }
        
        barkoderView.config?.scanningIndicatorAlwaysVisible = visible
        
        result(nil)
    }
    
    private func setDynamicExposure(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let dynamicExposure = call.arguments as? Int else {
            return
        }
        
        barkoderView.setDynamicExposure(dynamicExposure)
        
        result(nil)
    }
    
    private func setExposureCompensationSequence(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let values = call.arguments as? [NSNumber] else {
            return
        }
        
        barkoderView.setExposureCompensationSequence(values.map { $0.floatValue })
        
        result(nil)
    }
    
    private func setCentricFocusAndExposure(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.setCentricFocusAndExposure(enabled)
        
        result(nil)
    }
    
    private func setEnableComposite(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enableComposite = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.decoderConfig?.enableComposite = Int32(enableComposite)
        
        result(nil)
    }
    
    private func setVideoStabilization(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else {
            return
        }
        
        barkoderView.setVideoStabilization(enabled)
        
        result(nil)
    }
    
    private func setCamera(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int,
        let cameraPosition = BarkoderView.BarkoderCameraPosition(rawValue: value) else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.INVALID_CAMERA_POSITION.errorCode,
                    message: BarkoderFlutterErrors.INVALID_CAMERA_POSITION.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        barkoderView.setCamera(cameraPosition)
        
        result(nil)
    }
    
    private func setShowDuplicatesLocations(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else { return }
        
        barkoderView.config?.showDuplicatesLocations = value
        
        result(nil)
    }

    private func setARMode(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int,
              let mode = BarkoderARMode(rawValue: index) else { return }
        
        barkoderView.config?.arConfig.arMode = mode
        
        result(nil)
    }

    private func setARResultDisappearanceDelayMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else { return }
        
        barkoderView.config?.arConfig.resultDisappearanceDelayMs = value
        
        result(nil)
    }

    private func setARLocationTransitionSpeed(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.locationTransitionSpeed = value
        
        result(nil)
    }

    private func setAROverlayRefresh(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int,
              let refresh = BarkoderAROverlayRefresh(rawValue: index) else { return }
        
        barkoderView.config?.arConfig.overlayRefresh = refresh
        
        result(nil)
    }

    private func setARSelectedLocationColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hex = call.arguments as? String else { return }
        
        barkoderView.config?.arConfig.selectedLocationColor = UIColor(hexString: hex, result: result)
        
        result(nil)
    }

    private func setARNonSelectedLocationColor(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hex = call.arguments as? String else { return }
        
        barkoderView.config?.arConfig.nonSelectedLocationColor = UIColor(hexString: hex, result: result)
        
        result(nil)
    }

    private func setARSelectedLocationLineWidth(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let width = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.selectedLocationLineWidth = width
        
        result(nil)
    }

    private func setARNonSelectedLocationLineWidth(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let width = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.nonSelectedLocationLineWidth = width
        
        result(nil)
    }

    private func setARLocationType(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int,
              let type = BarkoderARLocationType(rawValue: index) else { return }
        
        barkoderView.config?.arConfig.locationType = type
        
        result(nil)
    }

    private func setARDoubleTapToFreezeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else { return }

        barkoderView.config?.arConfig.doubleTapToFreezeEnabled = enabled
        
        result(nil)
    }
    
    private func setARImageResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else { return }

        barkoderView.config?.arConfig.imageResultEnabled = enabled
        
        result(nil)
    }
    
    private func setARBarcodeThumbnailOnResultEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else { return }

        barkoderView.config?.arConfig.barcodeThumbnailOnResult = enabled
        
        result(nil)
    }
    
    private func setARResultLimit(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else { return }
        barkoderView.config?.arConfig.resultLimit = value
        result(nil)
    }

    private func setARContinueScanningOnLimit(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else { return }
        barkoderView.config?.arConfig.continueScanningOnLimit = enabled
        result(nil)
    }

    private func setAREmitResultsAtSessionEndOnly(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let enabled = call.arguments as? Bool else { return }
        barkoderView.config?.arConfig.emitResultsAtSessionEndOnly = enabled
        result(nil)
    }

    private func setARReturnOnlyMatchedResults(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else { return }
        barkoderView.config?.arConfig.returnOnlyMatchedResults = value
        result(nil)
    }

    private func setARDisplayOnlyMatchedResults(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else { return }
        barkoderView.config?.arConfig.displayOnlyMatchedResults = value
        result(nil)
    }

    private func setARHeaderHeight(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let height = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.headerHeight = height
        
        result(nil)
    }

    private func setARHeaderShowMode(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let index = call.arguments as? Int,
              let mode = BarkoderARHeaderShowMode(rawValue: index) else { return }
        
        barkoderView.config?.arConfig.headerShowMode = mode
        
        result(nil)
    }

    private func setARHeaderMaxTextHeight(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.headerMaxTextHeight = value
        
        result(nil)
    }

    private func setARHeaderMinTextHeight(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.headerMinTextHeight = value
        
        result(nil)
    }

    private func setARHeaderTextColorSelected(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hex = call.arguments as? String else { return }
        
        barkoderView.config?.arConfig.headerTextColorSelected = UIColor(hexString: hex, result: result)
        
        result(nil)
    }

    private func setARHeaderTextColorNonSelected(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let hex = call.arguments as? String else { return }
        
        barkoderView.config?.arConfig.headerTextColorNonSelected = UIColor(hexString: hex, result: result)
        
        result(nil)
    }

    private func setARHeaderHorizontalTextMargin(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.headerHorizontalTextMargin = value
        
        result(nil)
    }

    private func setARHeaderVerticalTextMargin(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Float else { return }
        
        barkoderView.config?.arConfig.headerVerticalTextMargin = value
        
        result(nil)
    }

    private func setARHeaderTextFormat(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? String else { return }
        
        barkoderView.config?.arConfig.headerTextFormat = value
        
        result(nil)
    }
    
    private func configureCloseButton(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let visible = arguments["visible"] as? Bool,
              let positionX = (arguments["positionX"] as? NSNumber)?.doubleValue,
              let positionY = (arguments["positionY"] as? NSNumber)?.doubleValue,
              let iconSize = (arguments["iconSize"] as? NSNumber)?.doubleValue,
              let tintColorHex = arguments["tintColor"] as? String,
              let backgroundColorHex = arguments["backgroundColor"] as? String,
              let cornerRadius = (arguments["cornerRadius"] as? NSNumber)?.doubleValue,
              let padding = (arguments["padding"] as? NSNumber)?.doubleValue,
              let useCustomIcon = arguments["useCustomIcon"] as? Bool,
              let base64customIcon = arguments["customIcon"] as? String
        else { return }

        let position         = NSValue(cgPoint: CGPoint(x: CGFloat(positionX), y: CGFloat(positionY)))
        let iconSizeNum      = NSNumber(value: iconSize)
        let cornerRadiusNum  = NSNumber(value: cornerRadius)
        let paddingNum       = NSNumber(value: padding)
        let useCustomIconNum = NSNumber(value: useCustomIcon)

        let tintColor        = UIColor.fromHexOrNil(tintColorHex)
        let backgroundColor  = UIColor.fromHexOrNil(backgroundColorHex)

        let customImage = Util.image(fromBase64: base64customIcon)

        let onClose: () -> Void = { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.uiEventsHandler.sink?("closeButtonTapped")
            }
        }

        barkoderView.configureCloseButton(
            visible: visible,
            position: position,
            iconSize: iconSizeNum,
            tintColor: tintColor,
            backgroundColor: backgroundColor,
            cornerRadius: cornerRadiusNum,
            padding: paddingNum,
            useCustomIcon: useCustomIconNum,
            customIcon: customImage,
            onClose: onClose
        )

        result(nil)
    }
    
    private func configureFlashButton(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let visible = arguments["visible"] as? Bool,
              let positionX = (arguments["positionX"] as? NSNumber)?.doubleValue,
              let positionY = (arguments["positionY"] as? NSNumber)?.doubleValue,
              let iconSize = (arguments["iconSize"] as? NSNumber)?.doubleValue,
              let tintColorHex = arguments["tintColor"] as? String,
              let backgroundColorHex = arguments["backgroundColor"] as? String,
              let cornerRadius = (arguments["cornerRadius"] as? NSNumber)?.doubleValue,
              let padding = (arguments["padding"] as? NSNumber)?.doubleValue,
              let useCustomIcon = arguments["useCustomIcon"] as? Bool,
              let base64customIconFlashOn = arguments["customIconFlashOn"] as? String,
              let base64customIconFlashOff = arguments["customIconFlashOff"] as? String
        else { return }

        let position         = NSValue(cgPoint: CGPoint(x: CGFloat(positionX), y: CGFloat(positionY)))
        let iconSizeNum      = NSNumber(value: iconSize)
        let cornerRadiusNum  = NSNumber(value: cornerRadius)
        let paddingNum       = NSNumber(value: padding)
        let useCustomIconNum = NSNumber(value: useCustomIcon)

        let tintColor        = UIColor.fromHexOrNil(tintColorHex)
        let backgroundColor  = UIColor.fromHexOrNil(backgroundColorHex)
        
        let customIconFlashOn = Util.image(fromBase64: base64customIconFlashOn)
        let customIconFlashOff = Util.image(fromBase64: base64customIconFlashOff)

        barkoderView.configureFlashButton(
            visible: visible,
            position: position,
            iconSize: iconSizeNum,
            tintColor: tintColor,
            backgroundColor: backgroundColor,
            cornerRadius: cornerRadiusNum,
            padding: paddingNum,
            useCustomIcon: useCustomIconNum,
            customIconFlashOn: customIconFlashOn,
            customIconFlashOff: customIconFlashOff
        )

        result(nil)
    }
    
    private func configureZoomButton(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let visible = arguments["visible"] as? Bool,
              let positionX = (arguments["positionX"] as? NSNumber)?.doubleValue,
              let positionY = (arguments["positionY"] as? NSNumber)?.doubleValue,
              let iconSize = (arguments["iconSize"] as? NSNumber)?.doubleValue,
              let tintColorHex = arguments["tintColor"] as? String,
              let backgroundColorHex = arguments["backgroundColor"] as? String,
              let cornerRadius = (arguments["cornerRadius"] as? NSNumber)?.doubleValue,
              let padding = (arguments["padding"] as? NSNumber)?.doubleValue,
              let useCustomIcon = arguments["useCustomIcon"] as? Bool,
              let base64customIconZoomedIn = arguments["customIconZoomedIn"] as? String,
              let base64customIconZoomedOut = arguments["customIconZoomedOut"] as? String,
              let zoomedInFactor = (arguments["zoomedInFactor"] as? NSNumber)?.doubleValue,
              let zoomedOutFactor = (arguments["zoomedOutFactor"] as? NSNumber)?.doubleValue
        else { return }

        let position            = NSValue(cgPoint: CGPoint(x: CGFloat(positionX), y: CGFloat(positionY)))
        let iconSizeNum         = NSNumber(value: iconSize)
        let cornerRadiusNum     = NSNumber(value: cornerRadius)
        let paddingNum          = NSNumber(value: padding)
        let zoomedInFactorNum   = NSNumber(value: zoomedInFactor)
        let zoomedOutFactorNum  = NSNumber(value: zoomedOutFactor)
        let useCustomIconNum    = NSNumber(value: useCustomIcon)

        let tintColor        = UIColor.fromHexOrNil(tintColorHex)
        let backgroundColor  = UIColor.fromHexOrNil(backgroundColorHex)
        
        let customIconZoomedIn = Util.image(fromBase64: base64customIconZoomedIn)
        let customIconZoomedOut = Util.image(fromBase64: base64customIconZoomedOut)

        barkoderView.configureZoomButton(
            visible: visible,
            position: position,
            iconSize: iconSizeNum,
            tintColor: tintColor,
            backgroundColor: backgroundColor,
            cornerRadius: cornerRadiusNum,
            padding: paddingNum,
            useCustomIcon: useCustomIconNum,
            customIconZoomedIn: customIconZoomedIn,
            customIconZoomedOut: customIconZoomedOut,
            zoomedInFactor: zoomedInFactorNum,
            zoomedOutFactor: zoomedOutFactorNum
        )

        result(nil)
    }
    
    private func selectVisibleBarcodes(_ result: @escaping FlutterResult) {
        barkoderView.selectVisibleBarcodes()
        
        result(nil)
    }
    
    private func resetARCache(_ result: @escaping FlutterResult) {
        barkoderView.resetARCache()
        
        result(nil)
    }
    
    private func setPowerSavingMode(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let powerSavingMode = call.arguments as? Int else {
            return
        }
        
        barkoderView.config?.powerSavingMode = powerSavingMode
        
        result(nil)
    }
     
    
    private func setLocationCornerRadius(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.locationCornerRadius = Float(value)
        
        result(nil)
    }
    
    private func setShowFrameCandidates(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.showFrameCandidates = value
        
        result(nil)
    }
    
    private func setAutoBoostEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.autoBoostEnabled = value
        
        result(nil)
    }
    
    private func setResultConfirmationResetOnNewBarcodeMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.resultConfirmationResetOnNewBarcodeMs = value
        
        result(nil)
    }
    
    private func setScanLayout(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? String else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.scanLayout = value
        
        result(nil)
    }
    
    private func setARUseGyroscope(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.useGyroscope = value
        
        result(nil)
    }
    
    private func setARHideOutsideScanArea(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.hideOutsideScanArea = value
        
        result(nil)
    }
    
    private func setARCornerRadius(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.cornerRadius = Float(value)
        
        result(nil)
    }
    
    private func setARScanLayoutAutoAccept(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.scanLayoutAutoAccept = value
        
        result(nil)
    }
    
    private func setARScanLayoutTextInside(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.scanLayoutTextInside = value
        
        result(nil)
    }
    
    private func setARLocationTransitionAcceleration(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.locationTransitionAcceleration = Float(value)
        
        result(nil)
    }
    
    private func setARLocationTransitionDeceleration(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.locationTransitionDeceleration = Float(value)
        
        result(nil)
    }
    
    private func setARAppearDurationMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.appearDurationMs = value
        
        result(nil)
    }
    
    private func setARAppearStartPercent(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.appearStartPercent = value
        
        result(nil)
    }
    
    private func setARAppearCurve(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.appearCurve = value
        
        result(nil)
    }
    
    private func setARRevealMaxSpeedPercent(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.revealMaxSpeedPercent = Float(value)
        
        result(nil)
    }
    
    private func setARGlideMaxJump(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.glideMaxJump = Float(value)
        
        result(nil)
    }
    
    private func setARSkipTrackedRegions(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.skipTrackedRegions = value
        
        result(nil)
    }
    
    private func setARSkipRefreshMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.skipRefreshMs = value
        
        result(nil)
    }
    
    private func setARSkipMaxResults(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.skipMaxResults = value
        
        result(nil)
    }
    
    private func setARSkipMaxSpeedPercent(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Double else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.skipMaxSpeedPercent = Float(value)
        
        result(nil)
    }
    
    private func setARSkipLookWhileMoving(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.skipLookWhileMoving = value
        
        result(nil)
    }
    
    private func setARShowSkippedShade(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Bool else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.showSkippedShade = value
        
        result(nil)
    }
    
    private func setARPredictionMaxMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.predictionMaxMs = value
        
        result(nil)
    }

    private func setARDecodingTimeoutMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.arConfig.decodingTimeoutMs = value
        
        result(nil)
    }
    
    private func setQrEffort(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.qr.effort = Int32(value)
        
        result(nil)
    }
    
    private func setQrSmartGrid(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.qr.smartGrid = Int32(value)
        
        result(nil)
    }
    
    private func setQrDeblur(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.qr.deblur = Int32(value)
        
        result(nil)
    }
    
    private func setDatamatrixEffort(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.datamatrix.effort = Int32(value)
        
        result(nil)
    }
    
    private func setDatamatrixSmartGrid(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.datamatrix.smartGrid = Int32(value)
        
        result(nil)
    }
    
    private func setDatamatrixDeblur(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.datamatrix.deblur = Int32(value)
        
        result(nil)
    }
    
    private func setPdf417Effort(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.pdf417.effort = Int32(value)
        
        result(nil)
    }
    
    private func setPdf417Deblur(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.pdf417.deblur = Int32(value)
        
        result(nil)
    }
    
    private func setAztecSmartGrid(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.aztec.smartGrid = Int32(value)
        
        result(nil)
    }
    
    private func setAztecDeblur(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.aztec.deblur = Int32(value)
        
        result(nil)
    }
    
    private func setCode128Deblur(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.code128Deblur = Int32(value)
        
        result(nil)
    }

    private func setDecodingTimeoutMs(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let value = call.arguments as? Int else {
            result(invalidArgumentError("value"))
            return
        }
        
        barkoderView.config?.decoderConfig?.decodingTimeoutMs = Int32(value)
        
        result(nil)
    }
    
    private func checkScanLayout(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let layout = call.arguments as? String else {
            result(invalidArgumentError("value"))
            return
        }
        
        result(Config.checkScanLayout(layout))
    }
    
    private func resetScanLayout(_ result: @escaping FlutterResult) {
        barkoderView.resetScanLayout()
        
        result(nil)
    }
    
    private func acceptScanLayout(_ result: @escaping FlutterResult) {
        barkoderView.acceptScanLayout()
        
        result(nil)
    }
    
    private func configureScanLayoutButtons(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any] ?? [:]
        
        var frame: NSValue?
        if let frameMap = arguments["frame"] as? [String: Any] {
            guard let x = frameMap["x"] as? Double,
                  let y = frameMap["y"] as? Double,
                  let width = frameMap["width"] as? Double,
                  let height = frameMap["height"] as? Double else {
                result(invalidArgumentError("frame"))
                return
            }
            frame = NSValue(cgRect: CGRect(x: x, y: y, width: width, height: height))
        }
        
        // An option left out keeps the SDK's default
        barkoderView.configureScanLayoutButtons(
            visible: arguments["visible"] as? Bool ?? true,
            frame: frame,
            resetTitle: arguments["resetTitle"] as? String,
            acceptTitle: arguments["acceptTitle"] as? String,
            resetIcon: Util.image(fromBase64: arguments["resetIcon"] as? String),
            acceptIcon: Util.image(fromBase64: arguments["acceptIcon"] as? String),
            titleColor: UIColor.fromHexOrNil(arguments["titleColor"] as? String),
            resetColor: UIColor.fromHexOrNil(arguments["resetColor"] as? String),
            acceptColorWaiting: UIColor.fromHexOrNil(arguments["acceptColorWaiting"] as? String),
            acceptColorRequired: UIColor.fromHexOrNil(arguments["acceptColorRequired"] as? String),
            acceptColorComplete: UIColor.fromHexOrNil(arguments["acceptColorComplete"] as? String),
            cornerRadius: (arguments["cornerRadius"] as? Double).map { NSNumber(value: $0) }
        ) { [weak self] state in
            self?.uiEventsHandler.sink?(Util.scanLayoutStateToJsonString(state))
        }
        
        result(nil)
    }
    
    private func setRoiExposureMetering(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let sizePercent = call.arguments as? Int else {
            result(invalidArgumentError("sizePercent"))
            return
        }
        
        barkoderView.setROIExposureMetering(sizePercent: sizePercent)
        
        result(nil)
    }
    
    private func setOcrTextLanguages(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let languages = call.arguments as? [String] else {
            result(invalidArgumentError("languages"))
            return
        }
        
        barkoderView.config?.decoderConfig?.ocrText.languages = languages
        
        result(nil)
    }
    
    private func addMLModelFile(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let path = arguments["path"] as? String else {
            result(invalidArgumentError("type, path"))
            return
        }
        
        var error: NSString?
        let added = Config.addMLModelFile(type, path: path, name: arguments["name"] as? String, error: &error)
        result(mlModelResult(added, error))
    }
    
    private func addMLModelData(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let data = arguments["data"] as? FlutterStandardTypedData else {
            result(invalidArgumentError("type, data"))
            return
        }
        
        var error: NSString?
        let added = Config.addMLModelData(type, data: data.data, name: arguments["name"] as? String, error: &error)
        result(mlModelResult(added, error))
    }
    
    private func addMLModelFolder(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let path = arguments["path"] as? String else {
            result(invalidArgumentError("type, path"))
            return
        }
        
        var error: NSString?
        let added = Config.addMLModelFolder(type, path: path, error: &error)
        result(mlModelResult(added, error))
    }
    
    private func setMLModel(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let index = arguments["index"] as? Int else {
            result(invalidArgumentError("type, index"))
            return
        }
        
        var error: NSString?
        let selected = Config.setMLModel(type, index: Int32(index), error: &error)
        result(mlModelResult(selected, error))
    }
    
    private func setMLModelByName(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let name = arguments["name"] as? String else {
            result(invalidArgumentError("type, name"))
            return
        }
        
        var error: NSString?
        let selected = Config.setMLModelByName(type, name: name, error: &error)
        result(mlModelResult(selected, error))
    }
}

// MARK: - Getters

extension BarkoderPlatformView {
    
    private func isFlashAvailable(_ result: @escaping FlutterResult) {
        barkoderView.isFlashAvailable { flashAvailable in
            result(flashAvailable)
        }
    }

    private func isPreviewMirrored(_ result: @escaping FlutterResult) {
        result(barkoderView.previewMirrored)
    }
    
    private func isCloseSessionOnResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.closeSessionOnResultEnabled)
    }
    
    private func isImageResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.imageResultEnabled)
    }
    
    private func isLocationInImageResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.locationInImageResultEnabled)
    }
    
    private func isLocationInPreviewEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.locationInPreviewEnabled)
    }
    
    private func isPinchToZoomEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.pinchToZoomEnabled)
    }
    
    private func isRegionOfInterestVisible(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.regionOfInterestVisible)
    }
    
    private func isBeepOnSuccessEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.beepOnSuccessEnabled)
    }
    
    private func isVibrateOnSuccessEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.vibrateOnSuccessEnabled)
    }
    
    private func getVersion(_ result: @escaping FlutterResult) {
        result(iBarkoder.GetVersion())
    }
    
    private func getLibVersion(_ result: @escaping FlutterResult) {
        result(iBarkoder.getLibVersion())
    }

    private func getLocationLineColorHex(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.locationLineColor.toHex())
    }
    
    private func getRoiLineColorHex(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.roiLineColor.toHex())
    }
    
    private func getRoiOverlayBackgroundColorHex(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.roiOverlayBackgroundColor.toHex())
    }
    
    private func getMaxZoomFactor(_ result: @escaping FlutterResult) {
        barkoderView.getMaxZoomFactor { maxZoomFactor in
            result(maxZoomFactor)
        }
    }
    
    private func getCurrentZoomFactor(_ result: @escaping FlutterResult) {
        result(barkoderView.getCurrentZoomFactor())
    }
    
    private func getLocationLineWidth(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.locationLineWidth)
    }
    
    private func getRoiLineWidth(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.roiLineWidth)
    }
    
    private func getRegionOfInterest(_ result: @escaping FlutterResult) {
        guard let roi = barkoderView.config?.getRegionOfInterest() else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorCode,
                    message: BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        result([roi.minX, roi.minY, roi.width, roi.height])
    }
        
    private func getBarcodeTypeLengthRange(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let typeRawValue = call.arguments as? UInt32,
              let decoderConfig = barkoderView.config?.decoderConfig else {
            return
        }
        
        guard let specificConfig = SpecificConfig(decoderType: .init(rawValue: typeRawValue)) else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        switch specificConfig.decoderType() {
        case Code128:
            result([decoderConfig.code128.minimumLength, decoderConfig.code128.maximumLength])
        case Code93:
            result([decoderConfig.code93.minimumLength, decoderConfig.code93.maximumLength])
        case Code11:
            result([decoderConfig.code11.minimumLength, decoderConfig.code11.maximumLength])
        case Msi:
            result([decoderConfig.msi.minimumLength, decoderConfig.msi.maximumLength])
        case Codabar:
            result([decoderConfig.codabar.minimumLength, decoderConfig.codabar.maximumLength])
        case Code39:
            result([decoderConfig.code39.minimumLength, decoderConfig.code39.maximumLength])
        case Pharmacode:
            result([decoderConfig.pharmacode.minimumLength, decoderConfig.pharmacode.maximumLength])
        case PharmacodeTwoTrack:
            result([decoderConfig.pharmacodeTwoTrack.minimumLength, decoderConfig.pharmacodeTwoTrack.maximumLength])
        default:
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED.errorMessage,
                    details: nil
                )
            )
        }
    }
    
    private func getMsiChecksumType(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.msi.checksum.rawValue)
    }
    
    private func getCode39ChecksumType(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.code39.checksum.rawValue)
    }
    
    private func getCode11ChecksumType(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.code11.checksum.rawValue)
    }
    
    private func getEncodingCharacterSet(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.encodingCharacterSet)
    }

    private func getMatchFilter(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.matchFilter)
    }

    private func getReturnOnlyMatchedResults(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.returnOnlyMatchedResults)
    }
    
    private func getDecodingSpeed(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.decodingSpeed.rawValue)
    }
    
    private func getFormattingType(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.formatting.rawValue)
    }
    
    private func getThreadsLimit(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.getThreadsLimit())
    }
    
    private func getMaximumResultsCount(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.maximumResultsCount)
    }
    
    private func isBarcodeTypeEnabled(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let typeRawValue = call.arguments as? UInt32,
              let decoderConfig = barkoderView.config?.decoderConfig else {
            return
        }
        
        guard let specificConfig = SpecificConfig(decoderType: .init(rawValue: typeRawValue)) else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                    details: nil
                )
            )
            return
        }
        
        switch specificConfig.decoderType() {
        case Aztec:
            result(decoderConfig.aztec.enabled)
        case AztecCompact:
            result(decoderConfig.aztecCompact.enabled)
        case QR:
            result(decoderConfig.qr.enabled)
        case QRMicro:
            result(decoderConfig.qrMicro.enabled)
        case Code128:
            result(decoderConfig.code128.enabled)
        case Code93:
            result(decoderConfig.code93.enabled)
        case Code39:
            result(decoderConfig.code39.enabled)
        case Codabar:
            result(decoderConfig.codabar.enabled)
        case Code11:
            result(decoderConfig.code11.enabled)
        case Msi:
            result(decoderConfig.msi.enabled)
        case UpcA:
            result(decoderConfig.upcA.enabled)
        case UpcE:
            result(decoderConfig.upcE.enabled)
        case UpcE1:
            result(decoderConfig.upcE1.enabled)
        case Ean13:
            result(decoderConfig.ean13.enabled)
        case Ean8:
            result(decoderConfig.ean8.enabled)
        case PDF417:
            result(decoderConfig.pdf417.enabled)
        case PDF417Micro:
            result(decoderConfig.pdf417Micro.enabled)
        case Datamatrix:
            result(decoderConfig.datamatrix.enabled)
        case Code25:
            result(decoderConfig.code25.enabled)
        case Interleaved25:
            result(decoderConfig.interleaved25.enabled)
        case ITF14:
            result(decoderConfig.itf14.enabled)
        case IATA25:
            result(decoderConfig.iata25.enabled)
        case Matrix25:
            result(decoderConfig.matrix25.enabled)
        case Datalogic25:
            result(decoderConfig.datalogic25.enabled)
        case COOP25:
            result(decoderConfig.coop25.enabled)
        case Code32:
            result(decoderConfig.code32.enabled)
        case Telepen:
            result(decoderConfig.telepen.enabled)
        case Dotcode:
            result(decoderConfig.dotcode.enabled)
        case IDDocument:
            result(decoderConfig.idDocument.enabled)
        case Databar14:
            result(decoderConfig.databar14.enabled)
        case DatabarLimited:
            result(decoderConfig.databarLimited.enabled)
        case DatabarExpanded:
            result(decoderConfig.databarExpanded.enabled)
        case PostalIMB:
            result(decoderConfig.postalIMB.enabled)
        case Postnet:
            result(decoderConfig.postnet.enabled)
        case Planet:
            result(decoderConfig.planet.enabled)
        case AustralianPost:
            result(decoderConfig.australianPost.enabled)
        case RoyalMail:
            result(decoderConfig.royalMail.enabled)
        case KIX:
            result(decoderConfig.kix.enabled)
        case JapanesePost:
            result(decoderConfig.japanesePost.enabled)
        case MaxiCode:
            result(decoderConfig.maxiCode.enabled)
        case OCRText:
            result(decoderConfig.ocrText.enabled)
        case RMQR:
            result(decoderConfig.rmqr.enabled)
        case Pharmacode:
            result(decoderConfig.pharmacode.enabled)
        case PharmacodeTwoTrack:
            result(decoderConfig.pharmacodeTwoTrack.enabled)
        case UPU4State:
            result(decoderConfig.upu4State.enabled)
        case CanadaPost:
            result(decoderConfig.canadaPost.enabled)
        case HanXin:
            result(decoderConfig.hanXin.enabled)
        case Mailmark:
            result(decoderConfig.mailmark.enabled)
        case CEPNet:
            result(decoderConfig.cepnet.enabled)
        default:
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                    details: nil
                )
            )
        }
    }
    
    private func getMulticodeCachingEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.getMulticodeCachingEnabled())
    }
    
    private func getMulticodeCachingDuration(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.getMulticodeCachingDuration())
    }
    
    private func isUpcEanDeblurEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.upcEanDeblur)
    }
    
    private func isMisshaped1DEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.enableMisshaped1D)
    }
    
    private func isVINRestrictionsEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.enableVINRestrictions)
    }
    
    private func isBarcodeThumbnailOnResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.barcodeThumbnailOnResult)
    }

    private func getThresholdBetweenDuplicatesScans(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.thresholdBetweenDuplicatesScans)
    }

    private func getResultConfirmationCount(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.resultConfirmationCount)
    }

    private func getResultConfirmationTimeoutMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.resultConfirmationTimeoutMs)
    }

    private func getResultConfirmationMinDurationMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.resultConfirmationMinDurationMs)
    }

    private func getBarkoderResolution(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.barkoderResolution.rawValue)
    }

    private func getRoiCenterMark(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.roiCenterMark.rawValue)
    }
    
    private func isDatamatrixDpmModeEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.datamatrix.dpmMode == 1 ? true : false)
    }
    
    private func isQrDpmModeEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qr.dpmMode == 1 ? true : false)
    }
    
    private func isQrMultiPartMergeEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qr.multiPartMerge)
    }
    
    private func isQrMicroDpmModeEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qrMicro.dpmMode == 1 ? true : false)
    }
    
    private func isIdDocumentMasterChecksumEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.idDocument.masterChecksum.rawValue == 1 ? true : false)
    }
    
    private func getScanningIndicatorColorHex(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.scanningIndicatorColor.toHex())
    }
    
    private func getScanningIndicatorWidth(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.scanningIndicatorWidth)
    }
    
    private func getScanningIndicatorAnimation(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.scanningIndicatorAnimation)
    }
    
    private func isScanningIndicatorAlwaysVisible(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.scanningIndicatorAlwaysVisible)
    }
    
    private func getShowDuplicatesLocations(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.showDuplicatesLocations)
    }
    
    private func getARMode(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.arMode.rawValue)
    }

    private func getARResultDisappearanceDelayMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.resultDisappearanceDelayMs)
    }

    private func getARLocationTransitionSpeed(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.locationTransitionSpeed)
    }

    private func getAROverlayRefresh(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.overlayRefresh.rawValue)
    }

    private func getARSelectedLocationColor(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.selectedLocationColor.toHex())
    }

    private func getARNonSelectedLocationColor(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.nonSelectedLocationColor.toHex())
    }

    private func getARSelectedLocationLineWidth(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.selectedLocationLineWidth)
    }

    private func getARNonSelectedLocationLineWidth(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.nonSelectedLocationLineWidth)
    }

    private func getARLocationType(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.locationType.rawValue)
    }

    private func isARDoubleTapToFreezeEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.doubleTapToFreezeEnabled)
    }
    
    private func isARImageResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.imageResultEnabled)
    }
    
    private func isARBarcodeThumbnailOnResultEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.barcodeThumbnailOnResult)
    }
    
    private func getARResultLimit(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.resultLimit)
    }

    private func getARContinueScanningOnLimit(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.continueScanningOnLimit)
    }

    private func getAREmitResultsAtSessionEndOnly(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.emitResultsAtSessionEndOnly)
    }

    private func getARReturnOnlyMatchedResults(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.returnOnlyMatchedResults)
    }

    private func getARDisplayOnlyMatchedResults(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.displayOnlyMatchedResults)
    }

    private func getARHeaderHeight(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerHeight)
    }

    private func getARHeaderShowMode(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerShowMode.rawValue)
    }

    private func getARHeaderMaxTextHeight(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerMaxTextHeight)
    }

    private func getARHeaderMinTextHeight(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerMinTextHeight)
    }

    private func getARHeaderTextColorSelected(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerTextColorSelected.toHex())
    }

    private func getARHeaderTextColorNonSelected(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerTextColorNonSelected.toHex())
    }

    private func getARHeaderHorizontalTextMargin(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerHorizontalTextMargin)
    }

    private func getARHeaderVerticalTextMargin(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerVerticalTextMargin)
    }

    private func getARHeaderTextFormat(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.headerTextFormat)
    }
    
    private func getPowerSavingMode(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.powerSavingMode)
    }
    
    private func getDeviceId(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.getDeviceId())
    }
    
    private func getLocationCornerRadius(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.locationCornerRadius)
    }
    
    private func getShowFrameCandidates(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.showFrameCandidates)
    }
    
    private func isAutoBoostEnabled(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.autoBoostEnabled)
    }
    
    private func getResultConfirmationResetOnNewBarcodeMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.resultConfirmationResetOnNewBarcodeMs)
    }
    
    private func getScanLayout(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.scanLayout)
    }
    
    private func getARUseGyroscope(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.useGyroscope)
    }
    
    private func getARHideOutsideScanArea(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.hideOutsideScanArea)
    }
    
    private func getARCornerRadius(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.cornerRadius)
    }
    
    private func getARScanLayoutAutoAccept(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.scanLayoutAutoAccept)
    }
    
    private func getARScanLayoutTextInside(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.scanLayoutTextInside)
    }
    
    private func getARLocationTransitionAcceleration(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.locationTransitionAcceleration)
    }
    
    private func getARLocationTransitionDeceleration(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.locationTransitionDeceleration)
    }
    
    private func getARAppearDurationMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.appearDurationMs)
    }
    
    private func getARAppearStartPercent(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.appearStartPercent)
    }
    
    private func getARAppearCurve(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.appearCurve)
    }
    
    private func getARRevealMaxSpeedPercent(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.revealMaxSpeedPercent)
    }
    
    private func getARGlideMaxJump(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.glideMaxJump)
    }
    
    private func getARSkipTrackedRegions(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.skipTrackedRegions)
    }
    
    private func getARSkipRefreshMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.skipRefreshMs)
    }
    
    private func getARSkipMaxResults(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.skipMaxResults)
    }
    
    private func getARSkipMaxSpeedPercent(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.skipMaxSpeedPercent)
    }
    
    private func getARSkipLookWhileMoving(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.skipLookWhileMoving)
    }
    
    private func getARShowSkippedShade(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.showSkippedShade)
    }
    
    private func getARPredictionMaxMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.predictionMaxMs)
    }

    private func getARDecodingTimeoutMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.arConfig.decodingTimeoutMs)
    }
    
    private func getQrEffort(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qr.effort)
    }
    
    private func getQrSmartGrid(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qr.smartGrid)
    }
    
    private func getQrDeblur(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.qr.deblur)
    }
    
    private func getDatamatrixEffort(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.datamatrix.effort)
    }
    
    private func getDatamatrixSmartGrid(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.datamatrix.smartGrid)
    }
    
    private func getDatamatrixDeblur(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.datamatrix.deblur)
    }
    
    private func getPdf417Effort(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.pdf417.effort)
    }
    
    private func getPdf417Deblur(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.pdf417.deblur)
    }
    
    private func getAztecSmartGrid(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.aztec.smartGrid)
    }
    
    private func getAztecDeblur(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.aztec.deblur)
    }
    
    private func getCode128Deblur(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.code128Deblur)
    }

    private func getDecodingTimeoutMs(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.decodingTimeoutMs)
    }
    
    private func getOcrTextLanguages(_ result: @escaping FlutterResult) {
        result(barkoderView.config?.decoderConfig?.ocrText.languages ?? [])
    }
    
    private func getAvailableTextLanguages(_ result: @escaping FlutterResult) {
        result(Config.getAvailableTextLanguages())
    }
    
    private func getMLModelCount(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let type = mlModelType(call.arguments) else {
            result(invalidArgumentError("type"))
            return
        }
        
        result(Int(Config.getMLModelCount(type)))
    }
    
    private func getMLModelInfo(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let index = arguments["index"] as? Int else {
            result(invalidArgumentError("type, index"))
            return
        }
        
        // As JSON, which Dart decodes (the same as on Android); nil for a wrong index
        guard let info = Config.getMLModelInfo(type, index: Int32(index)),
              let infoData = try? JSONSerialization.data(withJSONObject: info) else {
            result(nil)
            return
        }
        result(String(data: infoData, encoding: .utf8))
    }
    
    private func getMLModel(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let type = mlModelType(call.arguments) else {
            result(invalidArgumentError("type"))
            return
        }
        
        result(Int(Config.getMLModel(type)))
    }

    private func setBarcodeTypeDecodingMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let typeRawValue = arguments["type"] as? Int,
              let method = decodingMethodOf(arguments["method"]) else {
            result(invalidArgumentError("type, method"))
            return
        }

        guard let decoderConfig = barkoderView.config?.decoderConfig,
              let specificConfig = specificConfigRef(decoderConfig, typeRawValue) else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                    details: nil
                )
            )
            return
        }

        specificConfig.decodingMethod = method
        result(nil)
    }

    private func getBarcodeTypeDecodingMethod(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let typeRawValue = call.arguments as? Int else {
            result(invalidArgumentError("type"))
            return
        }

        guard let decoderConfig = barkoderView.config?.decoderConfig,
              let specificConfig = specificConfigRef(decoderConfig, typeRawValue) else {
            result(
                FlutterError(
                    code: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorCode,
                    message: BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED.errorMessage,
                    details: nil
                )
            )
            return
        }

        result(Int(specificConfig.decodingMethod.rawValue))
    }

    private func setCustomOptionString(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let option = arguments["option"] as? String,
              let value = arguments["value"] as? String else {
            result(invalidArgumentError("option, value"))
            return
        }

        result(Int(barkoderView.config?.decoderConfig?.setcustomOptionString(option, value: value) ?? -1))
    }

    private func getCustomOptionString(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let option = call.arguments as? String else {
            result(invalidArgumentError("option"))
            return
        }

        result(barkoderView.config?.decoderConfig?.getcustomOptionString(option) ?? "")
    }

    private func setGlobalOption(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let option = globalOptionOf(arguments["option"]),
              let value = arguments["value"] as? Int else {
            result(invalidArgumentError("option, value"))
            return
        }

        result(Int(Config.setGlobalOption(option, value: Int32(value))))
    }

    private func getGlobalOption(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let option = globalOptionOf(call.arguments) else {
            result(invalidArgumentError("option"))
            return
        }

        result(Int(Config.getGlobalOption(option)))
    }

    private func addMLModelAsset(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let path = arguments["path"] as? String else {
            result(invalidArgumentError("type, path"))
            return
        }

        var error: NSString?
        let added = Config.addMLModelFile(type, path: flutterAssetPath(path), name: arguments["name"] as? String, error: &error)
        result(mlModelResult(added, error))
    }

    private func addMLModelAssets(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let arguments = call.arguments as? [String: Any],
              let type = mlModelType(arguments["type"]),
              let path = arguments["path"] as? String else {
            result(invalidArgumentError("type, path"))
            return
        }

        var error: NSString?
        let added = Config.addMLModelFolder(type, path: flutterAssetPath(path), error: &error)
        result(mlModelResult(added, error))
    }
}

// MARK: - Helpers

private extension BarkoderPlatformView {

    // How a 1D barcode type is read, by its number (BarkoderDecodingMethod); nil for an unknown number
    func decodingMethodOf(_ value: Any?) -> DecodingMethod? {
        guard let value = value as? Int, value >= 0, value <= Int(DecodingMethod_LineAndSegmented.rawValue) else {
            return nil
        }
        return DecodingMethod(rawValue: UInt32(value))
    }

    // A global option of the lib by its number (BarkoderGlobalOption); nil for an unknown number
    func globalOptionOf(_ value: Any?) -> GlobalOption? {
        guard let value = value as? Int, value >= 0, value <= Int(GlobalOption_SetMaximumTotalThreads.rawValue) else {
            return nil
        }
        return GlobalOption(rawValue: UInt32(value))
    }

    // The decoder config of a barcode type (BarcodeType number) inside the scanner's config; nil for an unknown number
    func specificConfigRef(_ decoderConfig: Config, _ typeRawValue: Int) -> SpecificConfig? {
        guard typeRawValue >= 0 else {
            return nil
        }
        switch DecoderType(rawValue: UInt32(typeRawValue)) {
        case Aztec: return decoderConfig.aztec
        case AztecCompact: return decoderConfig.aztecCompact
        case QR: return decoderConfig.qr
        case QRMicro: return decoderConfig.qrMicro
        case Code128: return decoderConfig.code128
        case Code93: return decoderConfig.code93
        case Code39: return decoderConfig.code39
        case Codabar: return decoderConfig.codabar
        case Code11: return decoderConfig.code11
        case Msi: return decoderConfig.msi
        case UpcA: return decoderConfig.upcA
        case UpcE: return decoderConfig.upcE
        case UpcE1: return decoderConfig.upcE1
        case Ean13: return decoderConfig.ean13
        case Ean8: return decoderConfig.ean8
        case PDF417: return decoderConfig.pdf417
        case PDF417Micro: return decoderConfig.pdf417Micro
        case Datamatrix: return decoderConfig.datamatrix
        case Code25: return decoderConfig.code25
        case Interleaved25: return decoderConfig.interleaved25
        case ITF14: return decoderConfig.itf14
        case IATA25: return decoderConfig.iata25
        case Matrix25: return decoderConfig.matrix25
        case Datalogic25: return decoderConfig.datalogic25
        case COOP25: return decoderConfig.coop25
        case Code32: return decoderConfig.code32
        case Telepen: return decoderConfig.telepen
        case Dotcode: return decoderConfig.dotcode
        case IDDocument: return decoderConfig.idDocument
        case Databar14: return decoderConfig.databar14
        case DatabarLimited: return decoderConfig.databarLimited
        case DatabarExpanded: return decoderConfig.databarExpanded
        case PostalIMB: return decoderConfig.postalIMB
        case Postnet: return decoderConfig.postnet
        case Planet: return decoderConfig.planet
        case AustralianPost: return decoderConfig.australianPost
        case RoyalMail: return decoderConfig.royalMail
        case KIX: return decoderConfig.kix
        case JapanesePost: return decoderConfig.japanesePost
        case MaxiCode: return decoderConfig.maxiCode
        case OCRText: return decoderConfig.ocrText
        case RMQR: return decoderConfig.rmqr
        case Pharmacode: return decoderConfig.pharmacode
        case PharmacodeTwoTrack: return decoderConfig.pharmacodeTwoTrack
        case UPU4State: return decoderConfig.upu4State
        case CanadaPost: return decoderConfig.canadaPost
        case HanXin: return decoderConfig.hanXin
        case Mailmark: return decoderConfig.mailmark
        case CEPNet: return decoderConfig.cepnet
        default: return nil
        }
    }

    // A Flutter asset (as in pubspec.yaml), as Flutter packs it in the app bundle
    func flutterAssetPath(_ path: String) -> String {
        return Bundle.main.bundleURL.appendingPathComponent(FlutterDartProject.lookupKey(forAsset: path)).path
    }
    
    // A missing or invalid argument: answered, so the Dart future doesn't wait forever
    func invalidArgumentError(_ name: String) -> FlutterError {
        return FlutterError(code: "error", message: "Missing or invalid argument: \(name)", details: nil)
    }
    
    // The ML model type by its number (BarkoderMLModelType's index in Dart); nil for an unknown number
    func mlModelType(_ value: Any?) -> BKModelType? {
        switch value as? Int {
        case BKModelType.locator.rawValue:
            return .locator
        case BKModelType.mrzOcr.rawValue:
            return .mrzOcr
        default:
            return nil
        }
    }
    
    // The result of an ML model call: the SDK's number and its error text
    func mlModelResult(_ result: Int32, _ error: NSString?) -> [String: Any] {
        return ["result": Int(result), "error": (error as String?) ?? ""]
    }
}
