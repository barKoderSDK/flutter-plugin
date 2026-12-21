package com.barkoder_flutter;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.RectF;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.view.View;

import com.barkoder.Barkoder;
import com.barkoder.BarkoderConfig;
import com.barkoder.BarkoderHelper;
import com.barkoder.BarkoderLog;
import com.barkoder.BarkoderView;
import com.barkoder.enums.BarkoderARHeaderShowMode;
import com.barkoder.enums.BarkoderARLocationType;
import com.barkoder.enums.BarkoderARMode;
import com.barkoder.enums.BarkoderResolution;
import com.barkoder.enums.BarkoderCameraPosition;
import com.barkoder.enums.BarkoderRoiCenterMark;
import com.barkoder.overlaymanager.BarkoderAROverlayRefresh;

import org.json.JSONObject;

import java.lang.ref.SoftReference;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.FlutterInjector;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.platform.PlatformView;

@SuppressWarnings("NullableProblems") // To avoid androidX library
class BarkoderFlutterView implements PlatformView, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private static final String TAG = BarkoderFlutterView.class.getSimpleName();

    private static final String METHOD_CHANEL_NAME = "barkoder_flutter";
    private static final String SCANNING_RESULTS_EVENT_NAME = "barkoder_flutter_scanningResultsEvent";
    private static final String UI_EVENTS_EVENT_NAME        = "barkoder_flutter_uiEvents";
    private static final String LICENSE_PARAM_KEY = "licenseKey";

    private MethodChannel methodChannel;
    private EventChannel scanningResultsEvent;
    private EventChannel.EventSink scanningResultsEventSink;

    private EventChannel uiEventsEvent;
    private EventChannel.EventSink uiEventsEventSink;

    private BarkoderView bkdView;

    BarkoderFlutterView(Activity context, Map<String, Object> creationParams, BinaryMessenger binaryMessenger) {
        BarkoderLog.i(TAG, "Initializing BarkoderFlutterView");

        bkdView = new BarkoderView(context);
        configureBarkoderView(context, creationParams);

        methodChannel = new MethodChannel(binaryMessenger, METHOD_CHANEL_NAME);
        methodChannel.setMethodCallHandler(this);

        scanningResultsEvent = new EventChannel(binaryMessenger, SCANNING_RESULTS_EVENT_NAME);
        // If we have more events in the future we will need to create local callbacks
        scanningResultsEvent.setStreamHandler(this);

        uiEventsEvent = new EventChannel(binaryMessenger, UI_EVENTS_EVENT_NAME);
        uiEventsEvent.setStreamHandler(new EventChannel.StreamHandler() {
            @Override public void onListen(Object arguments, EventChannel.EventSink events) {
                uiEventsEventSink = events;
            }
            @Override public void onCancel(Object arguments) {
                uiEventsEventSink = null;
            }
        });
    }

    @Override
    public View getView() {
        BarkoderLog.i(TAG, "get BarkoderFlutterView");

        return bkdView;
    }

    @Override
    public void dispose() {
        BarkoderLog.i(TAG, "dispose BarkoderFlutterView");

        scanningResultsEvent.setStreamHandler(null);
        if (uiEventsEvent != null) uiEventsEvent.setStreamHandler(null);
        methodChannel.setMethodCallHandler(null);
        bkdView.stopScanning();

        scanningResultsEventSink = null;
        uiEventsEventSink = null;
        scanningResultsEvent = null;
        uiEventsEvent = null;
        methodChannel = null;
        bkdView = null;
    }

    @Override
    public void onListen(Object arguments, EventChannel.EventSink events) {
        scanningResultsEventSink = events;
    }

    @Override
    public void onCancel(Object arguments) {
        //NO-OP
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        if (bkdView == null) {
            if ("stopScanning".equals(call.method)) {
                result.success(null);
                return;
            }

            BarkoderLog.i(TAG, "Method called after BarkoderView destroyed: " + call.method);

            sendErrorResult(BarkoderFlutterErrors.BARKODER_VIEW_DESTROYED, null, result);
            return;
        }

        switch (call.method) {
            case "getMaxZoomFactor":
                getMaxZoomFactor(result);
                break;
            case "getCurrentZoomFactor":
                getCurrentZoomFactor(result);
                break;
            case "setZoomFactor":
                setZoomFactor((double) call.arguments, result);
                break;
            case "isFlashAvailable":
                isFlashAvailable(result);
                break;
            case "setFlashEnabled":
                setFlashEnabled((boolean) call.arguments, result);
                break;
            case "setPreviewMirrored":
                setPreviewMirrored((boolean) call.arguments, result);
                break;
            case "isPreviewMirrored":
                isPreviewMirrored(result);
                break;
            case "startCamera":
                startCamera(result);
                break;
            case "startScanning":
                startScanning(result);
                break;
            case "stopScanning":
                stopScanning(result);
                break;
            case "pauseScanning":
                pauseScanning(result);
                break;
            case "freezeScanning":
                freezeScanning(result);
                break;
            case "unfreezeScanning":
                unfreezeScanning(result);
                break;
            case "captureImage":
                captureImage(result);
                break;
            case "scanImage":
                scanImage((String) call.arguments, result);
                break;
            case "getLocationLineColorHex":
                getLocationLineColorHex(result);
                break;
            case "setLocationLineColor":
                setLocationLineColor((String) call.arguments, result);
                break;
            case "getLocationLineWidth":
                getLocationLineWidth(result);
                break;
            case "setLocationLineWidth":
                setLocationLineWidth((double) call.arguments, result);
                break;
            case "getRoiLineColorHex":
                getRoiLineColorHex(result);
                break;
            case "setRoiLineColor":
                setRoiLineColor((String) call.arguments, result);
                break;
            case "getRoiLineWidth":
                getRoiLineWidth(result);
                break;
            case "setRoiLineWidth":
                setRoiLineWidth((double) call.arguments, result);
                break;
            case "getRoiOverlayBackgroundColorHex":
                getRoiOverlayBackgroundColorHex(result);
                break;
            case "setRoiOverlayBackgroundColor":
                setRoiOverlayBackgroundColor((String) call.arguments, result);
                break;
            case "isCloseSessionOnResultEnabled":
                isCloseSessionOnResultEnabled(result);
                break;
            case "setCloseSessionOnResultEnabled":
                setCloseSessionOnResultEnabled((boolean) call.arguments, result);
                break;
            case "isImageResultEnabled":
                isImageResultEnabled(result);
                break;
            case "setImageResultEnabled":
                setImageResultEnabled((boolean) call.arguments, result);
                break;
            case "isLocationInImageResultEnabled":
                isLocationInImageResultEnabled(result);
                break;
            case "setLocationInImageResultEnabled":
                setLocationInImageResultEnabled((boolean) call.arguments, result);
                break;
            case "getRegionOfInterest":
                getRegionOfInterest(result);
                break;
            case "setRegionOfInterest":
                // Intentional
                // noinspection ConstantConditions
                setRegionOfInterest(call.argument("left"), call.argument("top"),
                        call.argument("width"), call.argument("height"), result);
                break;
            case "getThreadsLimit":
                getThreadsLimit(result);
                break;
            case "setThreadsLimit":
                setThreadsLimit((int) call.arguments, result);
                break;
            case "isLocationInPreviewEnabled":
                isLocationInPreviewEnabled(result);
                break;
            case "setLocationInPreviewEnabled":
                setLocationInPreviewEnabled((boolean) call.arguments, result);
                break;
            case "isPinchToZoomEnabled":
                isPinchToZoomEnabled(result);
                break;
            case "setPinchToZoomEnabled":
                setPinchToZoomEnabled((boolean) call.arguments, result);
                break;
            case "isRegionOfInterestVisible":
                isRegionOfInterestVisible(result);
                break;
            case "setRegionOfInterestVisible":
                setRegionOfInterestVisible((boolean) call.arguments, result);
                break;
            case "getBarkoderResolution":
                getBarkoderResolution(result);
                break;
            case "getRoiCenterMark":
                getRoiCenterMark(result);
                break;
            case "setBarkoderResolution":
                setBarkoderResolution((int) call.arguments, result);
                break;
            case "setRoiCenterMark":
                setRoiCenterMark((int) call.arguments, result);
                break;
            case "isBeepOnSuccessEnabled":
                isBeepOnSuccessEnabled(result);
                break;
            case "setBeepOnSuccessEnabled":
                setBeepOnSuccessEnabled((boolean) call.arguments, result);
                break;
            case "isVibrateOnSuccessEnabled":
                isVibrateOnSuccessEnabled(result);
                break;
            case "setVibrateOnSuccessEnabled":
                setVibrateOnSuccessEnabled((boolean) call.arguments, result);
                break;
            case "getVersion":
                getVersion(result);
                break;
            case "getLibVersion":
                getLibVersion(result);
                break;
            case "showLogMessages":
                showLogMessages((boolean) call.arguments, result);
                break;
            case "isBarcodeTypeEnabled":
                isBarcodeTypeEnabled((int) call.arguments, result);
                break;
            case "setBarcodeTypeEnabled":
                // Intentional
                // noinspection ConstantConditions
                setBarcodeTypeEnabled(call.argument("type"), call.argument("enabled"), result);
                break;
            case "getBarcodeTypeLengthRange":
                getBarcodeTypeLengthRange((int) call.arguments, result);
                break;
            case "setBarcodeTypeLengthRange":
                // Intentional
                // noinspection ConstantConditions
                setBarcodeTypeLengthRange(call.argument("type"), call.argument("min"),
                        call.argument("max"), result);
                break;
            case "getMsiChecksumType":
                getMsiChecksumType(result);
                break;
            case "setMsiChecksumType":
                setMsiChecksumType((int) call.arguments, result);
                break;
            case "getCode39ChecksumType":
                getCode39ChecksumType(result);
                break;
            case "setCode39ChecksumType":
                setCode39ChecksumType((int) call.arguments, result);
                break;
            case "getCode11ChecksumType":
                getCode11ChecksumType(result);
                break;
            case "setCode11ChecksumType":
                setCode11ChecksumType((int) call.arguments, result);
                break;
            case "getEncodingCharacterSet":
                getEncodingCharacterSet(result);
                break;
            case "setEncodingCharacterSet":
                setEncodingCharacterSet((String) call.arguments, result);
                break;
            case "getMatchFilter":
                getMatchFilter(result);
                break;
            case "setMatchFilter":
                setMatchFilter((String) call.arguments, result);
                break;
            case "getReturnOnlyMatchedResults":
                getReturnOnlyMatchedResults(result);
                break;
            case "setReturnOnlyMatchedResults":
                setReturnOnlyMatchedResults((boolean) call.arguments, result);
                break;
            case "getDecodingSpeed":
                getDecodingSpeed(result);
                break;
            case "setDecodingSpeed":
                setDecodingSpeed((int) call.arguments, result);
                break;
            case "getFormattingType":
                getFormattingType(result);
                break;
            case "setFormattingType":
                setFormattingType((int) call.arguments, result);
                break;
            case "setMaximumResultsCount":
                setMaximumResultsCount((int) call.arguments, result);
                break;
            case "getMaximumResultsCount":
                getMaximumResultsCount(result);
                break;
            case "setMulticodeCachingDuration":
                setMulticodeCachingDuration((int) call.arguments, result);
                break;
            case "setMulticodeCachingEnabled":
                setMulticodeCachingEnabled((boolean) call.arguments, result);
                break;
            case "setBarcodeThumbnailOnResultEnabled":
                setBarcodeThumbnailOnResultEnabled((boolean) call.arguments, result);
                break;
            case "setThresholdBetweenDuplicatesScans":
                setThresholdBetweenDuplicatesScans((int) call.arguments, result);
                break;
            case "setResultConfirmationCount":
                setResultConfirmationCount((int) call.arguments, result);
                break;
            case "setResultConfirmationTimeoutMs":
                setResultConfirmationTimeoutMs((int) call.arguments, result);
                break;
            case "setResultConfirmationMinDurationMs":
                setResultConfirmationMinDurationMs((int) call.arguments, result);
                break;
            case "setUpcEanDeblurEnabled":
                setUpcEanDeblurEnabled((boolean) call.arguments, result);
                break;
            case "setMisshaped1DEnabled":
                setMisshaped1DEnabled((boolean) call.arguments, result);
                break;
            case "setEnableVINRestrictions":
                setEnableVINRestrictions((boolean) call.arguments, result);
                break;
            case "setDatamatrixDpmModeEnabled":
                setDatamatrixDpmModeEnabled((boolean) call.arguments, result);
                break;
            case "isDatamatrixDpmModeEnabled":
                isDatamatrixDpmModeEnabled(result);
                break;
            case "setQrDpmModeEnabled":
                setQrDpmModeEnabled((boolean) call.arguments, result);
                break;
            case "isQrDpmModeEnabled":
                isQrDpmModeEnabled(result);
                break;
            case "setQrMultiPartMergeEnabled":
                setQrMultiPartMergeEnabled((boolean) call.arguments, result);
                break;
            case "isQrMultiPartMergeEnabled":
                isQrMultiPartMergeEnabled(result);
                break;
            case "setQrMicroDpmModeEnabled":
                setQrMicroDpmModeEnabled((boolean) call.arguments, result);
                break;
            case "isQrMicroDpmModeEnabled":
                isQrMicroDpmModeEnabled(result);
                break;
            case "setEnableMisshaped1DEnabled":
                setEnableMisshaped1DEnabled((boolean) call.arguments, result);
                break;
            case "isMisshaped1DEnabled":
                isMisshaped1DEnabled(result);
                break;
            case "isVINRestrictionsEnabled":
                isVINRestrictionsEnabled(result);
                break;
            case "isUpcEanDeblurEnabled":
                isUpcEanDeblurEnabled(result);
                break;
            case "isBarcodeThumbnailOnResultEnabled":
                isBarcodeThumbnailOnResultEnabled(result);
                break;
            case "getThresholdBetweenDuplicatesScans":
                getThresholdBetweenDuplicatesScans(result);
                break;
            case "getResultConfirmationCount":
                getResultConfirmationCount(result);
                break;
            case "getResultConfirmationTimeoutMs":
                getResultConfirmationTimeoutMs(result);
                break;
            case "getResultConfirmationMinDurationMs":
                getResultConfirmationMinDurationMs(result);
                break;
            case "getMulticodeCachingEnabled":
                getMulticodeCachingEnabled(result);
                break;
            case "getMulticodeCachingDuration":
                getMulticodeCachingDuration(result);
                break;
            case "configureBarkoder": //UNTIL THIS ONE TESTED
                configureBarkoder((String) call.arguments, result);
                break;
            case "setIdDocumentMasterChecksumEnabled":
                setIdDocumentMasterChecksumEnabled((boolean) call.arguments, result);
                break;
            case "isIdDocumentMasterChecksumEnabled":
                isIdDocumentMasterChecksumEnabled(result);
                break;
            case "setUPCEexpandToUPCA":
                setUPCEexpandToUPCA((boolean) call.arguments, result);
                break;
            case "setUPCE1expandToUPCA":
                setUPCE1expandToUPCA((boolean) call.arguments, result);
                break;
            case "setCustomOption":
                setCustomOption(call.argument("option"), call.argument("value"), result);
                break;
            case "setScanningIndicatorColor":
                setScanningIndicatorColor((String) call.arguments, result);
                break;
            case "getScanningIndicatorColorHex":
                getScanningIndicatorColorHex(result);
                break;
            case "setScanningIndicatorWidth":
                setScanningIndicatorWidth((double) call.arguments, result);
                break;
            case "getScanningIndicatorWidth":
                getScanningIndicatorWidth(result);
                break;
            case "setScanningIndicatorAnimation":
                setScanningIndicatorAnimation((int) call.arguments, result);
                break;
            case "getScanningIndicatorAnimation":
                getScanningIndicatorAnimation(result);
                break;
            case "setScanningIndicatorAlwaysVisible":
                setScanningIndicatorAlwaysVisible((boolean) call.arguments, result);
                break;
            case "isScanningIndicatorAlwaysVisible":
                isScanningIndicatorAlwaysVisible(result);
                break;
            case "setDynamicExposure":
                setDynamicExposure((int) call.arguments, result);
                break;
            case "setExposureCompensationSequence":
                setExposureCompensationSequence((List<Number>) call.arguments, result);
                break;
            case "setCentricFocusAndExposure":
                setCentricFocusAndExposure((boolean) call.arguments, result);
                break;
            case "setEnableComposite":
                setEnableComposite((int) call.arguments, result);
                break;
            case "setVideoStabilization":
                setVideoStabilization((boolean) call.arguments, result);
                break;
            case "setCamera":
                setCamera((int) call.arguments, result);
                break;
            case "setShowDuplicatesLocations":
                setShowDuplicatesLocations((boolean) call.arguments, result);
                break;
            case "setARMode":
                setARMode((int) call.arguments, result);
                break;
            case "setARResultDisappearanceDelayMs":
                setARResultDisappearanceDelayMs((int) call.arguments, result);
                break;
            case "setARLocationTransitionSpeed":
                setARLocationTransitionSpeed((double) call.arguments, result);
                break;
            case "setAROverlayRefresh":
                setAROverlayRefresh((int) call.arguments, result);
                break;
            case "setARSelectedLocationColor":
                setARSelectedLocationColor((String) call.arguments, result);
                break;
            case "setARNonSelectedLocationColor":
                setARNonSelectedLocationColor((String) call.arguments, result);
                break;
            case "setARSelectedLocationLineWidth":
                setARSelectedLocationLineWidth((double) call.arguments, result);
                break;
            case "setARNonSelectedLocationLineWidth":
                setARNonSelectedLocationLineWidth((double) call.arguments, result);
                break;
            case "setARLocationType":
                setARLocationType((int) call.arguments, result);
                break;
            case "setARDoubleTapToFreezeEnabled":
                setARDoubleTapToFreezeEnabled((boolean) call.arguments, result);
                break;
            case "setARImageResultEnabled":
                setARImageResultEnabled((boolean) call.arguments, result);
                break;
            case "setARBarcodeThumbnailOnResultEnabled":
                setARBarcodeThumbnailOnResultEnabled((boolean) call.arguments, result);
                break;
            case "setARResultLimit":
                setARResultLimit((int) call.arguments, result);
                break;
            case "setARContinueScanningOnLimit":
                setARContinueScanningOnLimit((boolean) call.arguments, result);
                break;
            case "setAREmitResultsAtSessionEndOnly":
                setAREmitResultsAtSessionEndOnly((boolean) call.arguments, result);
                break;
            case "setARReturnOnlyMatchedResults":
                setARReturnOnlyMatchedResults((boolean) call.arguments, result);
                break;
            case "setARDisplayOnlyMatchedResults":
                setARDisplayOnlyMatchedResults((boolean) call.arguments, result);
                break;
            case "setARHeaderHeight":
                setARHeaderHeight((double) call.arguments, result);
                break;
            case "setARHeaderShowMode":
                setARHeaderShowMode((int) call.arguments, result);
                break;
            case "setARHeaderMaxTextHeight":
                setARHeaderMaxTextHeight((double) call.arguments, result);
                break;
            case "setARHeaderMinTextHeight":
                setARHeaderMinTextHeight((double) call.arguments, result);
                break;
            case "setARHeaderTextColorSelected":
                setARHeaderTextColorSelected((String) call.arguments, result);
                break;
            case "setARHeaderTextColorNonSelected":
                setARHeaderTextColorNonSelected((String) call.arguments, result);
                break;
            case "setARHeaderHorizontalTextMargin":
                setARHeaderHorizontalTextMargin((double) call.arguments, result);
                break;
            case "setARHeaderVerticalTextMargin":
                setARHeaderVerticalTextMargin((double) call.arguments, result);
                break;
            case "setARHeaderTextFormat":
                setARHeaderTextFormat((String) call.arguments, result);
                break;
            case "configureCloseButton":
                configureCloseButton(call, result);
                break;
            case "configureFlashButton":
                configureFlashButton(call, result);
                break;
            case "configureZoomButton":
                configureZoomButton(call, result);
                break;
            case "selectVisibleBarcodes":
                selectVisibleBarcodes(result);
                break;
            case "resetARCache":
                resetARCache(result);
                break;
            case "getShowDuplicatesLocations":
                getShowDuplicatesLocations(result);
                break;
            case "getARMode":
                getARMode(result);
                break;
            case "getARResultDisappearanceDelayMs":
                getARResultDisappearanceDelayMs(result);
                break;
            case "getARLocationTransitionSpeed":
                getARLocationTransitionSpeed(result);
                break;
            case "getAROverlayRefresh":
                getAROverlayRefresh(result);
                break;
            case "getARSelectedLocationColor":
                getARSelectedLocationColor(result);
                break;
            case "getARNonSelectedLocationColor":
                getARNonSelectedLocationColor(result);
                break;
            case "getARSelectedLocationLineWidth":
                getARSelectedLocationLineWidth(result);
                break;
            case "getARNonSelectedLocationLineWidth":
                getARNonSelectedLocationLineWidth(result);
                break;
            case "getARLocationType":
                getARLocationType(result);
                break;
            case "isARDoubleTapToFreezeEnabled":
                isARDoubleTapToFreezeEnabled(result);
                break;
            case "isARImageResultEnabled":
                isARImageResultEnabled(result);
                break;
            case "isARBarcodeThumbnailOnResultEnabled":
                isARBarcodeThumbnailOnResultEnabled(result);
                break;
            case "getARResultLimit":
                getARResultLimit(result);
                break;
            case "getARContinueScanningOnLimit":
                getARContinueScanningOnLimit(result);
                break;
            case "getAREmitResultsAtSessionEndOnly":
                getAREmitResultsAtSessionEndOnly(result);
                break;
            case "getARReturnOnlyMatchedResults":
                getARReturnOnlyMatchedResults(result);
                break;
            case "getARDisplayOnlyMatchedResults":
                getARDisplayOnlyMatchedResults(result);
                break;
            case "getARHeaderHeight":
                getARHeaderHeight(result);
                break;
            case "getARHeaderShowMode":
                getARHeaderShowMode(result);
                break;
            case "getARHeaderMaxTextHeight":
                getARHeaderMaxTextHeight(result);
                break;
            case "getARHeaderMinTextHeight":
                getARHeaderMinTextHeight(result);
                break;
            case "getARHeaderTextColorSelected":
                getARHeaderTextColorSelected(result);
                break;
            case "getARHeaderTextColorNonSelected":
                getARHeaderTextColorNonSelected(result);
                break;
            case "getARHeaderHorizontalTextMargin":
                getARHeaderHorizontalTextMargin(result);
                break;
            case "getARHeaderVerticalTextMargin":
                getARHeaderVerticalTextMargin(result);
                break;
            case "getARHeaderTextFormat":
                getARHeaderTextFormat(result);
                break;
            case "setPowerSavingMode":
                setPowerSavingMode((int) call.arguments, result);
                break;
            case "getPowerSavingMode":
                getPowerSavingMode(result);
                break;
            case "getDeviceId":
                getDeviceId(result);
                break;
            case "setLocationCornerRadius":
                setLocationCornerRadius((double) call.arguments, result);
                break;
            case "setShowFrameCandidates":
                setShowFrameCandidates((boolean) call.arguments, result);
                break;
            case "setAutoBoostEnabled":
                setAutoBoostEnabled((boolean) call.arguments, result);
                break;
            case "setResultConfirmationResetOnNewBarcodeMs":
                setResultConfirmationResetOnNewBarcodeMs((int) call.arguments, result);
                break;
            case "setScanLayout":
                setScanLayout((String) call.arguments, result);
                break;
            case "setARUseGyroscope":
                setARUseGyroscope((boolean) call.arguments, result);
                break;
            case "setARHideOutsideScanArea":
                setARHideOutsideScanArea((boolean) call.arguments, result);
                break;
            case "setARCornerRadius":
                setARCornerRadius((double) call.arguments, result);
                break;
            case "setARScanLayoutAutoAccept":
                setARScanLayoutAutoAccept((boolean) call.arguments, result);
                break;
            case "setARScanLayoutTextInside":
                setARScanLayoutTextInside((boolean) call.arguments, result);
                break;
            case "setARLocationTransitionAcceleration":
                setARLocationTransitionAcceleration((double) call.arguments, result);
                break;
            case "setARLocationTransitionDeceleration":
                setARLocationTransitionDeceleration((double) call.arguments, result);
                break;
            case "setARAppearDurationMs":
                setARAppearDurationMs((int) call.arguments, result);
                break;
            case "setARAppearStartPercent":
                setARAppearStartPercent((int) call.arguments, result);
                break;
            case "setARAppearCurve":
                setARAppearCurve((int) call.arguments, result);
                break;
            case "setARRevealMaxSpeedPercent":
                setARRevealMaxSpeedPercent((double) call.arguments, result);
                break;
            case "setARGlideMaxJump":
                setARGlideMaxJump((double) call.arguments, result);
                break;
            case "setARSkipTrackedRegions":
                setARSkipTrackedRegions((boolean) call.arguments, result);
                break;
            case "setARSkipRefreshMs":
                setARSkipRefreshMs((int) call.arguments, result);
                break;
            case "setARSkipMaxResults":
                setARSkipMaxResults((int) call.arguments, result);
                break;
            case "setARSkipMaxSpeedPercent":
                setARSkipMaxSpeedPercent((double) call.arguments, result);
                break;
            case "setARSkipLookWhileMoving":
                setARSkipLookWhileMoving((boolean) call.arguments, result);
                break;
            case "setARShowSkippedShade":
                setARShowSkippedShade((boolean) call.arguments, result);
                break;
            case "setARPredictionMaxMs":
                setARPredictionMaxMs((int) call.arguments, result);
                break;
            case "setARDecodingTimeoutMs":
                setARDecodingTimeoutMs((int) call.arguments, result);
                break;
            case "setQrEffort":
                setQrEffort((int) call.arguments, result);
                break;
            case "setQrSmartGrid":
                setQrSmartGrid((int) call.arguments, result);
                break;
            case "setQrDeblur":
                setQrDeblur((int) call.arguments, result);
                break;
            case "setDatamatrixEffort":
                setDatamatrixEffort((int) call.arguments, result);
                break;
            case "setDatamatrixSmartGrid":
                setDatamatrixSmartGrid((int) call.arguments, result);
                break;
            case "setDatamatrixDeblur":
                setDatamatrixDeblur((int) call.arguments, result);
                break;
            case "setPdf417Effort":
                setPdf417Effort((int) call.arguments, result);
                break;
            case "setPdf417Deblur":
                setPdf417Deblur((int) call.arguments, result);
                break;
            case "setAztecSmartGrid":
                setAztecSmartGrid((int) call.arguments, result);
                break;
            case "setAztecDeblur":
                setAztecDeblur((int) call.arguments, result);
                break;
            case "setCode128Deblur":
                setCode128Deblur((int) call.arguments, result);
                break;
            case "setDecodingTimeoutMs":
                setDecodingTimeoutMs((int) call.arguments, result);
                break;
            case "getLocationCornerRadius":
                getLocationCornerRadius(result);
                break;
            case "getShowFrameCandidates":
                getShowFrameCandidates(result);
                break;
            case "isAutoBoostEnabled":
                isAutoBoostEnabled(result);
                break;
            case "getResultConfirmationResetOnNewBarcodeMs":
                getResultConfirmationResetOnNewBarcodeMs(result);
                break;
            case "getScanLayout":
                getScanLayout(result);
                break;
            case "getARUseGyroscope":
                getARUseGyroscope(result);
                break;
            case "getARHideOutsideScanArea":
                getARHideOutsideScanArea(result);
                break;
            case "getARCornerRadius":
                getARCornerRadius(result);
                break;
            case "getARScanLayoutAutoAccept":
                getARScanLayoutAutoAccept(result);
                break;
            case "getARScanLayoutTextInside":
                getARScanLayoutTextInside(result);
                break;
            case "getARLocationTransitionAcceleration":
                getARLocationTransitionAcceleration(result);
                break;
            case "getARLocationTransitionDeceleration":
                getARLocationTransitionDeceleration(result);
                break;
            case "getARAppearDurationMs":
                getARAppearDurationMs(result);
                break;
            case "getARAppearStartPercent":
                getARAppearStartPercent(result);
                break;
            case "getARAppearCurve":
                getARAppearCurve(result);
                break;
            case "getARRevealMaxSpeedPercent":
                getARRevealMaxSpeedPercent(result);
                break;
            case "getARGlideMaxJump":
                getARGlideMaxJump(result);
                break;
            case "getARSkipTrackedRegions":
                getARSkipTrackedRegions(result);
                break;
            case "getARSkipRefreshMs":
                getARSkipRefreshMs(result);
                break;
            case "getARSkipMaxResults":
                getARSkipMaxResults(result);
                break;
            case "getARSkipMaxSpeedPercent":
                getARSkipMaxSpeedPercent(result);
                break;
            case "getARSkipLookWhileMoving":
                getARSkipLookWhileMoving(result);
                break;
            case "getARShowSkippedShade":
                getARShowSkippedShade(result);
                break;
            case "getARPredictionMaxMs":
                getARPredictionMaxMs(result);
                break;
            case "getARDecodingTimeoutMs":
                getARDecodingTimeoutMs(result);
                break;
            case "getQrEffort":
                getQrEffort(result);
                break;
            case "getQrSmartGrid":
                getQrSmartGrid(result);
                break;
            case "getQrDeblur":
                getQrDeblur(result);
                break;
            case "getDatamatrixEffort":
                getDatamatrixEffort(result);
                break;
            case "getDatamatrixSmartGrid":
                getDatamatrixSmartGrid(result);
                break;
            case "getDatamatrixDeblur":
                getDatamatrixDeblur(result);
                break;
            case "getPdf417Effort":
                getPdf417Effort(result);
                break;
            case "getPdf417Deblur":
                getPdf417Deblur(result);
                break;
            case "getAztecSmartGrid":
                getAztecSmartGrid(result);
                break;
            case "getAztecDeblur":
                getAztecDeblur(result);
                break;
            case "getCode128Deblur":
                getCode128Deblur(result);
                break;
            case "getDecodingTimeoutMs":
                getDecodingTimeoutMs(result);
                break;
            case "checkScanLayout":
                checkScanLayout((String) call.arguments, result);
                break;
            case "resetScanLayout":
                resetScanLayout(result);
                break;
            case "acceptScanLayout":
                acceptScanLayout(result);
                break;
            case "configureScanLayoutButtons":
                configureScanLayoutButtons(call, result);
                break;
            case "setRoiExposureMetering":
                setRoiExposureMetering((int) call.arguments, result);
                break;
            case "setOcrTextLanguages":
                setOcrTextLanguages(call.arguments(), result);
                break;
            case "getOcrTextLanguages":
                getOcrTextLanguages(result);
                break;
            case "getAvailableTextLanguages":
                getAvailableTextLanguages(result);
                break;
            case "addMLModelFile":
                addMLModelFile(call, result);
                break;
            case "addMLModelData":
                addMLModelData(call, result);
                break;
            case "addMLModelFolder":
                addMLModelFolder(call, result);
                break;
            case "setMLModel":
                setMLModel(call, result);
                break;
            case "setMLModelByName":
                setMLModelByName(call, result);
                break;
            case "getMLModelCount":
                getMLModelCount((int) call.arguments, result);
                break;
            case "getMLModelInfo":
                getMLModelInfo(call, result);
                break;
            case "getMLModel":
                getMLModel((int) call.arguments, result);
                break;
            case "setBarcodeTypeDecodingMethod":
                setBarcodeTypeDecodingMethod(call.argument("type"), call.argument("method"), result);
                break;
            case "getBarcodeTypeDecodingMethod":
                getBarcodeTypeDecodingMethod((int) call.arguments, result);
                break;
            case "setCustomOptionString":
                setCustomOptionString(call.argument("option"), call.argument("value"), result);
                break;
            case "getCustomOptionString":
                getCustomOptionString((String) call.arguments, result);
                break;
            case "setGlobalOption":
                setGlobalOption(call.argument("option"), call.argument("value"), result);
                break;
            case "getGlobalOption":
                getGlobalOption((int) call.arguments, result);
                break;
            case "addMLModelAsset":
                addMLModelAsset(call, result);
                break;
            case "addMLModelAssets":
                addMLModelAssets(call, result);
                break;
            default:
                result.notImplemented();
        }
    }

    //region Methods

    private void getVersion(MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetVersion());
    }

    private void getLibVersion(MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetLibVersion());
    }

    private void setVibrateOnSuccessEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setVibrateOnSuccessEnabled(enabled);

        methodResult.success(null);
    }

    private void isVibrateOnSuccessEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isVibrateOnSuccessEnabled());
    }

    private void setBeepOnSuccessEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setBeepOnSuccessEnabled(enabled);

        methodResult.success(null);
    }

    private void isBeepOnSuccessEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isBeepOnSuccessEnabled());
    }

    private void setBarkoderResolution(int resolutionIndex, MethodChannel.Result methodResult) {
        try {
            BarkoderResolution bkdResolution = BarkoderResolution.values()[resolutionIndex];
            bkdView.config.setBarkoderResolution(bkdResolution);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.INVALID_RESOLUTION, ex.getMessage(), methodResult);
        }
    }

    private void getBarkoderResolution(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getBarkoderResolution().ordinal());
    }

    private void setRoiCenterMark(int index, MethodChannel.Result methodResult) {
        BarkoderRoiCenterMark roiCenterMark = BarkoderRoiCenterMark.values()[index];
        bkdView.config.setRoiCenterMark(roiCenterMark);

        methodResult.success(null);
    }

    private void getRoiCenterMark(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getRoiCenterMark().ordinal());
    }

    private void setRegionOfInterestVisible(boolean visible, MethodChannel.Result methodResult) {
        bkdView.config.setRegionOfInterestVisible(visible);

        methodResult.success(null);
    }

    private void isRegionOfInterestVisible(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isRegionOfInterestVisible());
    }

    private void setPinchToZoomEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setPinchToZoomEnabled(enabled);

        methodResult.success(null);
    }

    private void isPinchToZoomEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isPinchToZoomEnabled());
    }

    private void setLocationInPreviewEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setLocationInPreviewEnabled(enabled);

        methodResult.success(null);
    }

    private void isLocationInPreviewEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isLocationInPreviewEnabled());
    }

    private void setThreadsLimit(int threadsLimit, MethodChannel.Result methodResult) {
        try {
            BarkoderConfig.SetThreadsLimit(threadsLimit);

            methodResult.success(null);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.THREADS_LIMIT_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void getThreadsLimit(MethodChannel.Result methodResult) {
        methodResult.success(BarkoderConfig.GetThreadsLimit());
    }

    private void setRegionOfInterest(double left, double top, double width, double height, MethodChannel.Result methodResult) {
        try {
            bkdView.config.setRegionOfInterest((float) left, (float) top, (float) width, (float) height);

            methodResult.success(null);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.ROI_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void getRegionOfInterest(MethodChannel.Result methodResult) {
        Barkoder.BKRect roiRect = bkdView.config.getRegionOfInterest();

        methodResult.success(new float[]{
                roiRect.left, roiRect.top, roiRect.width, roiRect.height
        });
    }

    private void setLocationInImageResultEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setLocationInImageResultEnabled(enabled);

        methodResult.success(null);
    }

    private void isLocationInImageResultEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isLocationInImageResultEnabled());
    }

    private void setImageResultEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setImageResultEnabled(enabled);

        methodResult.success(null);
    }

    private void isImageResultEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isImageResultEnabled());
    }

    private void setCloseSessionOnResultEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.setCloseSessionOnResultEnabled(enabled);

        methodResult.success(null);
    }

    private void isCloseSessionOnResultEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isCloseSessionOnResultEnabled());
    }

    private void setRoiOverlayBackgroundColor(String hexColor, MethodChannel.Result methodResult) {
        try {
            bkdView.config.setRoiOverlayBackgroundColor(Util.hexColorToIntColor(hexColor));

            methodResult.success(null);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.COLOR_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void getRoiOverlayBackgroundColorHex(MethodChannel.Result methodResult) {
        String hexColor = String.format("#%08X", bkdView.config.getRoiOverlayBackgroundColor());

        methodResult.success(hexColor);
    }

    private void setRoiLineWidth(double width, MethodChannel.Result methodResult) {
        bkdView.config.setRoiLineWidth((float) width);

        methodResult.success(null);
    }

    private void getRoiLineWidth(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getRoiLineWidth());
    }

    private void setRoiLineColor(String hexColor, MethodChannel.Result methodResult) {
        try {
            bkdView.config.setRoiLineColor(Util.hexColorToIntColor(hexColor));

            methodResult.success(null);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.COLOR_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void getRoiLineColorHex(MethodChannel.Result methodResult) {
        String hexColor = String.format("#%08X", bkdView.config.getRoiLineColor());

        methodResult.success(hexColor);
    }

    private void setLocationLineWidth(double width, MethodChannel.Result methodResult) {
        bkdView.config.setLocationLineWidth((float) width);

        methodResult.success(null);
    }

    private void getLocationLineWidth(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getLocationLineWidth());
    }

    private void setLocationLineColor(String hexColor, MethodChannel.Result methodResult) {
        try {
            bkdView.config.setLocationLineColor(Util.hexColorToIntColor(hexColor));

            methodResult.success(null);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.COLOR_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void getLocationLineColorHex(MethodChannel.Result methodResult) {
        String hexColor = String.format("#%08X", bkdView.config.getLocationLineColor());

        methodResult.success(hexColor);
    }

    private void pauseScanning(MethodChannel.Result methodResult) {
        bkdView.pauseScanning();

        methodResult.success(null);
    }

    private void freezeScanning(MethodChannel.Result methodResult) {
        bkdView.freezeScanning();

        methodResult.success(null);
    }

    private void unfreezeScanning(MethodChannel.Result methodResult) {
        bkdView.unfreezeScanning();

        methodResult.success(null);
    }

    private void captureImage(MethodChannel.Result methodResult) {
        bkdView.captureImage();

        methodResult.success(null);
    }

    private void stopScanning(MethodChannel.Result methodResult) {
        bkdView.stopScanning();

        methodResult.success(null);
    }

    private void startScanning(MethodChannel.Result methodResult) {
        SoftReference<EventChannel.EventSink> scanningResultsEventSinkRef = new SoftReference<>(scanningResultsEventSink);

        bkdView.startScanning((results, thumbnails, resultImage) -> {
            EventChannel.EventSink sink = scanningResultsEventSinkRef.get();
            if (sink != null)
                sink.success(Util.barkoderResultsToJsonString(results, thumbnails, resultImage));
        });

        methodResult.success(null);
    }

    private void startCamera(MethodChannel.Result methodResult) {
        bkdView.startCamera();

        methodResult.success(null);
    }

    private void setFlashEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.setFlashEnabled(enabled);

        methodResult.success(null);
    }

    private void setPreviewMirrored(boolean mirrored, MethodChannel.Result methodResult) {
        bkdView.setPreviewMirrored(mirrored);

        methodResult.success(null);
    }

    private void isPreviewMirrored(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.isPreviewMirrored());
    }

    private void isFlashAvailable(MethodChannel.Result methodResult) {
        bkdView.isFlashAvailable(methodResult::success);
    }

    private void setZoomFactor(double factor, MethodChannel.Result methodResult) {
        bkdView.setZoomFactor((float) factor);

        methodResult.success(null);
    }

    private void getMaxZoomFactor(MethodChannel.Result methodResult) {
        bkdView.getMaxZoomFactor(methodResult::success);
    }

    private void getCurrentZoomFactor(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.getCurrentZoomFactor());
    }

    private void showLogMessages(boolean show, MethodChannel.Result methodResult) {
        BarkoderConfig.LogsEnabled = show;

        methodResult.success(null);
    }

    private void isBarcodeTypeEnabled(int barcodeTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                    bkdView.config.getDecoderConfig());

            if (specificConfig != null) {
                methodResult.success(specificConfig.enabled);
            } else {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
            }
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void setBarcodeTypeEnabled(int barcodeTypeOrdinal, boolean enabled, MethodChannel.Result methodResult) {
        try {
            final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                    bkdView.config.getDecoderConfig());

            if (specificConfig != null) {
                specificConfig.enabled = enabled;
                methodResult.success(null);
            } else {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
            }
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getBarcodeTypeLengthRange(int barcodeTypeOrdinal, MethodChannel.Result methodResult) {
        if (barcodeTypeOrdinal == Barkoder.BarcodeType.Code128.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code93.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code39.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Codabar.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code11.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Msi.ordinal() ||
                barcodeTypeOrdinal == Barkoder.DecoderType.Pharmacode.getValue() ||
                barcodeTypeOrdinal == Barkoder.DecoderType.PharmacodeTwoTrack.getValue()) {
            try {
                final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                        bkdView.config.getDecoderConfig());

                if (specificConfig != null) {
                    methodResult.success(Arrays.asList(specificConfig.minimumLength, specificConfig.maximumLength));
                } else {
                    sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
                }
            } catch (Exception ex) {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
            }
        } else {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED, null, methodResult);
        }
    }

    private void setBarcodeTypeLengthRange(int barcodeTypeOrdinal, int min, int max, MethodChannel.Result methodResult) {
        if (barcodeTypeOrdinal == Barkoder.BarcodeType.Code128.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code93.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code39.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Codabar.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Code11.ordinal() ||
                barcodeTypeOrdinal == Barkoder.BarcodeType.Msi.ordinal() ||
                barcodeTypeOrdinal == Barkoder.DecoderType.Pharmacode.getValue() ||
                barcodeTypeOrdinal == Barkoder.DecoderType.PharmacodeTwoTrack.getValue()) {
            try {
                final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                        bkdView.config.getDecoderConfig());

                if (specificConfig != null) {
                    if (specificConfig.setLengthRange(min, max) == 0)
                        methodResult.success(null);
                    else
                        sendErrorResult(BarkoderFlutterErrors.LENGTH_RANGE_NOT_VALID, null, methodResult);
                } else {
                    sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
                }
            } catch (Exception ex) {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
            }
        } else {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_SUPPORTED, null, methodResult);
        }
    }

    private void getMsiChecksumType(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Msi.checksumType.ordinal());
    }

    private void setMsiChecksumType(int checksumTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().Msi.checksumType = Barkoder.MsiChecksumType.valueOf(checksumTypeOrdinal);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.CHECKSUM_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getCode39ChecksumType(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Code39.checksumType.ordinal());
    }

    private void setCode39ChecksumType(int checksumTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().Code39.checksumType = Barkoder.Code39ChecksumType.valueOf(checksumTypeOrdinal);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.CHECKSUM_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getCode11ChecksumType(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Code11.checksumType.ordinal());
    }

    private void setCode11ChecksumType(int checksumTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().Code11.checksumType = Barkoder.Code11ChecksumType.valueOf(checksumTypeOrdinal);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.CHECKSUM_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getEncodingCharacterSet(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().encodingCharacterSet);
    }

    private void getMatchFilter(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().matchFilter);
    }

    private void getReturnOnlyMatchedResults(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().returnOnlyMatchedResults);
    }

    private void setEncodingCharacterSet(String characterSet, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().encodingCharacterSet = characterSet;

        methodResult.success(null);
    }

    private void setMatchFilter(String matchFilter, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().matchFilter = matchFilter;

        methodResult.success(null);
    }

    private void setReturnOnlyMatchedResults(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().returnOnlyMatchedResults = value;

        methodResult.success(null);
    }

    private void getDecodingSpeed(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().decodingSpeed.ordinal());
    }

    private void setDecodingSpeed(int decodingSpeedOrdinal, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().decodingSpeed = Barkoder.DecodingSpeed.valueOf(decodingSpeedOrdinal);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.DECODING_SPEED_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getFormattingType(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().formattingType.ordinal());
    }

    private void setFormattingType(int formattingTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().formattingType = Barkoder.FormattingType.valueOf(formattingTypeOrdinal);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.FORMATTING_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void setMaximumResultsCount(int maximumResultsCount, MethodChannel.Result methodResult) {
        try {
            bkdView.config.getDecoderConfig().maximumResultsCount = maximumResultsCount;
            
            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.MAXIMUM_RESULTS_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getMaximumResultsCount(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().maximumResultsCount);
    }

    private void setMulticodeCachingDuration(int multicodeCachingDuration, MethodChannel.Result methodResult) {
        BarkoderConfig.SetMulticodeCachingDuration(multicodeCachingDuration);

        methodResult.success(null);
    }

    private void setMulticodeCachingEnabled(boolean multicodeCachingEnabled, MethodChannel.Result methodResult) {
        BarkoderConfig.SetMulticodeCachingEnabled(multicodeCachingEnabled);

        methodResult.success(null);
    }

    private void setBarcodeThumbnailOnResultEnabled(boolean barcodeThumbnailOnResultEnabled, MethodChannel.Result methodResult) {
        bkdView.config.setThumbnailOnResultEnabled(barcodeThumbnailOnResultEnabled);

        methodResult.success(null);
    }

    private void setThresholdBetweenDuplicatesScans(int thresholdBetweenDuplicatesScans, MethodChannel.Result methodResult) {
        bkdView.config.setThresholdBetweenDuplicatesScans(thresholdBetweenDuplicatesScans);

        methodResult.success(null);
    }

    private void setResultConfirmationCount(int resultConfirmationCount, MethodChannel.Result methodResult) {
        bkdView.config.setResultConfirmationCount(resultConfirmationCount);

        methodResult.success(null);
    }

    private void setResultConfirmationTimeoutMs(int resultConfirmationTimeoutMs, MethodChannel.Result methodResult) {
        bkdView.config.setResultConfirmationTimeoutMs(resultConfirmationTimeoutMs);

        methodResult.success(null);
    }

    private void setResultConfirmationMinDurationMs(int resultConfirmationMinDurationMs, MethodChannel.Result methodResult) {
        bkdView.config.setResultConfirmationMinDurationMs(resultConfirmationMinDurationMs);

        methodResult.success(null);
    }

    private void setUpcEanDeblurEnabled(boolean upcEanDeblurEnabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().upcEanDeblur = upcEanDeblurEnabled;

        methodResult.success(null);
    }

    private void setMisshaped1DEnabled(boolean misshaped1DEnabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().enableMisshaped1D = misshaped1DEnabled;

        methodResult.success(null);
    }

    private void setEnableVINRestrictions(boolean enableVINRestrictions, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().enableVINRestrictions = enableVINRestrictions;

        methodResult.success(null);
    }

    private void setDatamatrixDpmModeEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Datamatrix.dpmMode = enabled;

        methodResult.success(null);
    }

    private void setQrDpmModeEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QR.dpmMode = enabled;

        methodResult.success(null);
    }

    private void setQrMultiPartMergeEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QR.multiPartMerge = enabled;

        methodResult.success(null);
    }

    private void setQrMicroDpmModeEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QRMicro.dpmMode = enabled;

        methodResult.success(null);
    }

    private void setEnableMisshaped1DEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().enableMisshaped1D = enabled;

        methodResult.success(null);
    }

    private void setIdDocumentMasterChecksumEnabled(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().IDDocument.masterChecksumType = Barkoder.StandardChecksumType.valueOf(enabled ? 1 : 0);

        methodResult.success(null);
    }

    private void setUPCEexpandToUPCA(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().UpcE.expandToUPCA = enabled;

        methodResult.success(null);
    }

    private void setUPCE1expandToUPCA(boolean enabled, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().UpcE1.expandToUPCA = enabled;

        methodResult.success(null);
    }

    private void setCustomOption(String option, int value, MethodChannel.Result methodResult) {
        Barkoder.SetCustomOption(bkdView.config.getDecoderConfig(), option, value);

        methodResult.success(null);
    }

    private void setScanningIndicatorColor(String hexColor, MethodChannel.Result methodResult) {
        try {
            bkdView.config.setScanningIndicatorColor(Util.hexColorToIntColor(hexColor));
            methodResult.success(true);
        } catch (IllegalArgumentException ex) {
            sendErrorResult(BarkoderFlutterErrors.COLOR_NOT_SET, ex.getMessage(), methodResult);
        }
    }

    private void setScanningIndicatorWidth(double width, MethodChannel.Result methodResult) {
        bkdView.config.setScanningIndicatorWidth((float) width);

        methodResult.success(null);
    }

    private void setScanningIndicatorAnimation(int animationType, MethodChannel.Result methodResult) {
        bkdView.config.setScanningIndicatorAnimation(animationType);

        methodResult.success(null);
    }

    private void setScanningIndicatorAlwaysVisible(boolean visible, MethodChannel.Result methodResult) {
        bkdView.config.setScanningIndicatorAlwaysVisible(visible);

        methodResult.success(null);
    }

    private void setDynamicExposure(int dynamicExposure, MethodChannel.Result methodResult) {
        bkdView.setDynamicExposure(dynamicExposure);

        methodResult.success(null);
    }

    private void setExposureCompensationSequence(List<Number> values, MethodChannel.Result methodResult) {
        float[] exposureCompensationSequence = new float[values.size()];
        for (int i = 0; i < values.size(); i++) {
            exposureCompensationSequence[i] = values.get(i).floatValue();
        }

        bkdView.setExposureCompensationSequence(exposureCompensationSequence);

        methodResult.success(null);
    }

    private void setCentricFocusAndExposure(boolean value, MethodChannel.Result methodResult) {
        bkdView.setCentricFocusAndExposure(value);

        methodResult.success(null);
    }

    private void setEnableComposite(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().enableComposite = value;

        methodResult.success(null);
    }

    private void setVideoStabilization(boolean value, MethodChannel.Result methodResult) {
        bkdView.setVideoStabilization(value);

        methodResult.success(null);
    }

    private void setCamera(int value, MethodChannel.Result methodResult) {
        if (value < 0 || value >= BarkoderCameraPosition.values().length) {
            sendErrorResult(BarkoderFlutterErrors.INVALID_CAMERA_POSITION, BarkoderFlutterErrors.INVALID_CAMERA_POSITION.getErrorMessage(), methodResult);
            return;
        }

        BarkoderCameraPosition cameraPosition = BarkoderCameraPosition.values()[value];
        bkdView.setCamera(cameraPosition);

        methodResult.success(null);
    }

    private void setShowDuplicatesLocations(boolean value, MethodChannel.Result result) {
        bkdView.config.setShowDuplicatesLocations(value);
        result.success(null);
    }

    private void setARMode(int value, MethodChannel.Result result) {
        BarkoderARMode arMode = BarkoderARMode.values()[value];
        bkdView.config.getArConfig().setARModeEnabled(arMode);
        result.success(null);
    }

    private void setARResultDisappearanceDelayMs(int value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setResultDisappearanceDelayMs(value);
        result.success(null);
    }

    private void setARLocationTransitionSpeed(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setLocationTransitionSpeed((float) value);
        result.success(null);
    }

    private void setAROverlayRefresh(int value, MethodChannel.Result result) {
        BarkoderAROverlayRefresh refresh = BarkoderAROverlayRefresh.values()[value];
        bkdView.config.getArConfig().setOverlayRefresh(refresh);
        result.success(null);
    }

    private void setARSelectedLocationColor(String hexColor, MethodChannel.Result result) {
        bkdView.config.getArConfig().setSelectedLocationColor(Util.hexColorToIntColor(hexColor));
        result.success(null);
    }

    private void setARNonSelectedLocationColor(String hexColor, MethodChannel.Result result) {
        bkdView.config.getArConfig().setNonSelectedLocationColor(Util.hexColorToIntColor(hexColor));
        result.success(null);
    }

    private void setARSelectedLocationLineWidth(double width, MethodChannel.Result result) {
        bkdView.config.getArConfig().setSelectedLocationLineWidth((float) width);
        result.success(null);
    }

    private void setARNonSelectedLocationLineWidth(double width, MethodChannel.Result result) {
        bkdView.config.getArConfig().setNonSelectedLocationLineWidth((float) width);
        result.success(null);
    }

    private void setARLocationType(int value, MethodChannel.Result result) {
        BarkoderARLocationType locationType = BarkoderARLocationType.values()[value];
        bkdView.config.getArConfig().setLocationType(locationType);
        result.success(null);
    }

    private void setARDoubleTapToFreezeEnabled(boolean enabled, MethodChannel.Result result) {
        bkdView.config.getArConfig().setDoubleTapToFreezeEnabled(enabled);
        result.success(null);
    }

    private void setARImageResultEnabled(boolean enabled, MethodChannel.Result result) {
        bkdView.config.getArConfig().setImageResultEnabled(enabled);
        result.success(null);
    }

    private void setARBarcodeThumbnailOnResultEnabled(boolean enabled, MethodChannel.Result result) {
        bkdView.config.getArConfig().setBarcodeThumbnailOnResultEnabled(enabled);
        result.success(null);
    }

    private void setARResultLimit(int value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setResultLimit(value);
        result.success(null);
    }

    private void setARContinueScanningOnLimit(boolean value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setContinueScanningOnLimit(value);
        result.success(null);
    }

    private void setAREmitResultsAtSessionEndOnly(boolean value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setEmitResultsAtSessionEndOnly(value);
        result.success(null);
    }

    private void setARReturnOnlyMatchedResults(boolean value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setReturnOnlyMatchedResults(value);
        result.success(null);
    }

    private void setARDisplayOnlyMatchedResults(boolean value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setDisplayOnlyMatchedResults(value);
        result.success(null);
    }

    private void setARHeaderHeight(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderHeight((float) value);
        result.success(null);
    }

    private void setARHeaderShowMode(int value, MethodChannel.Result result) {
        BarkoderARHeaderShowMode showMode = BarkoderARHeaderShowMode.values()[value];
        bkdView.config.getArConfig().setHeaderShowMode(showMode);
        result.success(null);
    }

    private void setARHeaderMaxTextHeight(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderMaxTextHeight((float) value);
        result.success(null);
    }

    private void setARHeaderMinTextHeight(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderMinTextHeight((float) value);
        result.success(null);
    }

    private void setARHeaderTextColorSelected(String hexColor, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderTextColorSelected(Util.hexColorToIntColor(hexColor));
        result.success(null);
    }

    private void setARHeaderTextColorNonSelected(String hexColor, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderTextColorNonSelected(Util.hexColorToIntColor(hexColor));
        result.success(null);
    }

    private void setARHeaderHorizontalTextMargin(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderHorizontalTextMargin((float) value);
        result.success(null);
    }

    private void setARHeaderVerticalTextMargin(double value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderVerticalTextMargin((float) value);
        result.success(null);
    }

    private void setARHeaderTextFormat(String value, MethodChannel.Result result) {
        bkdView.config.getArConfig().setHeaderTextFormat(value);
        result.success(null);
    }

    private void configureCloseButton(MethodCall call, MethodChannel.Result methodResult) {
        Boolean visible = call.argument("visible");
        Double positionX = call.argument("positionX");
        Double positionY = call.argument("positionY");
        Double iconSizeD     = call.argument("iconSize");
        Double cornerRadiusD = call.argument("cornerRadius");
        Double paddingD      = call.argument("padding");
        Float  iconSize      = iconSizeD == null ? null : iconSizeD.floatValue();
        Float  cornerRadius  = cornerRadiusD == null ? null : cornerRadiusD.floatValue();
        Float  padding       = paddingD == null ? null : paddingD.floatValue();

        String tintHex = call.argument("tintColor");
        String bgHex   = call.argument("backgroundColor");
        Integer tintColor        = Util.hexColorToIntColorOrNull(tintHex);
        Integer backgroundColor  = Util.hexColorToIntColorOrNull(bgHex);

        Boolean useCustomIcon = call.argument("useCustomIcon");

        String base64CustomIcon = call.argument("customIcon");
        final Bitmap customIcon = Util.decodeBase64BitmapOrNull(base64CustomIcon);

        bkdView.configureCloseButton(
                visible,
                new float[]{ positionX.floatValue(), positionY.floatValue() },
                iconSize,
                tintColor,
                backgroundColor,
                cornerRadius,
                padding,
                useCustomIcon,
                customIcon,
                () -> {
                    if (uiEventsEventSink != null) {
                        uiEventsEventSink.success("closeButtonTapped");
                    }
                }
        );
        methodResult.success(null);
    }

    private void configureFlashButton(MethodCall call, MethodChannel.Result methodResult) {
        Boolean visible = call.argument("visible");
        Double positionX = call.argument("positionX");
        Double positionY = call.argument("positionY");
        Double iconSizeD     = call.argument("iconSize");
        Double cornerRadiusD = call.argument("cornerRadius");
        Double paddingD      = call.argument("padding");
        Float  iconSize      = iconSizeD == null ? null : iconSizeD.floatValue();
        Float  cornerRadius  = cornerRadiusD == null ? null : cornerRadiusD.floatValue();
        Float  padding       = paddingD == null ? null : paddingD.floatValue();

        String tintHex = call.argument("tintColor");
        String bgHex   = call.argument("backgroundColor");
        Integer tintColor        = Util.hexColorToIntColorOrNull(tintHex);
        Integer backgroundColor  = Util.hexColorToIntColorOrNull(bgHex);

        Boolean useCustomIcon = call.argument("useCustomIcon");

        String base64On  = call.argument("customIconFlashOn");
        String base64Off = call.argument("customIconFlashOff");
        final Bitmap customIconFlashOn  = Util.decodeBase64BitmapOrNull(base64On);
        final Bitmap customIconFlashOff = Util.decodeBase64BitmapOrNull(base64Off);

        bkdView.configureFlashButton(
                visible,
                new float[]{ positionX.floatValue(), positionY.floatValue() },
                iconSize,
                tintColor,
                backgroundColor,
                cornerRadius,
                padding,
                useCustomIcon,
                customIconFlashOn,
                customIconFlashOff
        );
        methodResult.success(null);
    }

    private void configureZoomButton(MethodCall call, MethodChannel.Result methodResult) {
        Boolean visible = call.argument("visible");
        Double positionX = call.argument("positionX");
        Double positionY = call.argument("positionY");
        Double iconSizeD     = call.argument("iconSize");
        Double cornerRadiusD = call.argument("cornerRadius");
        Double paddingD      = call.argument("padding");
        Double zoomInD       = call.argument("zoomedInFactor");
        Double zoomOutD      = call.argument("zoomedOutFactor");
        Float  iconSize      = iconSizeD == null ? null : iconSizeD.floatValue();
        Float  cornerRadius  = cornerRadiusD == null ? null : cornerRadiusD.floatValue();
        Float  padding       = paddingD == null ? null : paddingD.floatValue();
        Float  zoomedInFactor  = zoomInD  == null ? null : zoomInD.floatValue();
        Float  zoomedOutFactor = zoomOutD == null ? null : zoomOutD.floatValue();

        String tintHex = call.argument("tintColor");
        String bgHex   = call.argument("backgroundColor");
        Integer tintColor        = Util.hexColorToIntColorOrNull(tintHex);
        Integer backgroundColor  = Util.hexColorToIntColorOrNull(bgHex);

        Boolean useCustomIcon = call.argument("useCustomIcon");

        String base64In  = call.argument("customIconZoomedIn");
        String base64Out = call.argument("customIconZoomedOut");
        final Bitmap customIconZoomedIn  = Util.decodeBase64BitmapOrNull(base64In);
        final Bitmap customIconZoomedOut = Util.decodeBase64BitmapOrNull(base64Out);

        bkdView.configureZoomButton(
                visible,
                new float[]{ positionX.floatValue(), positionY.floatValue() },
                iconSize,
                tintColor,
                backgroundColor,
                cornerRadius,
                padding,
                useCustomIcon,
                customIconZoomedIn,
                customIconZoomedOut,
                zoomedInFactor,
                zoomedOutFactor
        );
        methodResult.success(null);
    }

    private void selectVisibleBarcodes(MethodChannel.Result methodResult) {
        bkdView.selectVisibleBarcodes();

        methodResult.success(null);
    }

    private void resetARCache(MethodChannel.Result methodResult) {
        bkdView.resetArCache();

        methodResult.success(null);
    }

    private void setPowerSavingMode(int powerSavingMode, MethodChannel.Result methodResult) {
        bkdView.config.setPowerSavingMode(powerSavingMode);

        methodResult.success(null);
    }

    private void getShowDuplicatesLocations(MethodChannel.Result result) {
        result.success(bkdView.config.getShowDuplicatesLocations());
    }

    private void getARMode(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getARMode().ordinal());
    }

    private void getARResultDisappearanceDelayMs(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getResultDisappearanceDelayMs());
    }

    private void getARLocationTransitionSpeed(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getLocationTransitionSpeed());
    }

    private void getAROverlayRefresh(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getOverlayRefresh().ordinal());
    }

    private void getARSelectedLocationColor(MethodChannel.Result result) {
        String hexColor = String.format("#%08X", bkdView.config.getArConfig().getSelectedLocationColor());
        result.success(hexColor);
    }

    private void getARNonSelectedLocationColor(MethodChannel.Result result) {
        String hexColor = String.format("#%08X", bkdView.config.getArConfig().getNonSelectedLocationColor());
        result.success(hexColor);
    }

    private void getARSelectedLocationLineWidth(MethodChannel.Result result) {
        result.success((float) bkdView.config.getArConfig().getSelectedLocationLineWidth());
    }

    private void getARNonSelectedLocationLineWidth(MethodChannel.Result result) {
        result.success((float) bkdView.config.getArConfig().getNonSelectedLocationLineWidth());
    }

    private void getARLocationType(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getLocationType().ordinal());
    }

    private void isARDoubleTapToFreezeEnabled(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().isDoubleTapToFreezeEnabled());
    }

    private void isARImageResultEnabled(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().isImageResultEnabled());
    }

    private void isARBarcodeThumbnailOnResultEnabled(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().isBarcodeThumbnailOnResultEnabled());
    }

    private void getARResultLimit(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getResultLimit());
    }

    private void getARContinueScanningOnLimit(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getContinueScanningOnLimit());
    }

    private void getAREmitResultsAtSessionEndOnly(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getEmitResultsAtSessionEndOnly());
    }

    private void getARReturnOnlyMatchedResults(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getReturnOnlyMatchedResults());
    }

    private void getARDisplayOnlyMatchedResults(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getDisplayOnlyMatchedResults());
    }

    private void getARHeaderHeight(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderHeight());
    }

    private void getARHeaderShowMode(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderShowMode().ordinal());
    }

    private void getARHeaderMaxTextHeight(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderMaxTextHeight());
    }

    private void getARHeaderMinTextHeight(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderMinTextHeight());
    }

    private void getARHeaderTextColorSelected(MethodChannel.Result result) {
        String hexColor = String.format("#%08X", bkdView.config.getArConfig().getHeaderTextColorSelected());
        result.success(hexColor);
    }

    private void getARHeaderTextColorNonSelected(MethodChannel.Result result) {
        String hexColor = String.format("#%08X", bkdView.config.getArConfig().getHeaderTextColorNonSelected());
        result.success(hexColor);
    }

    private void getARHeaderHorizontalTextMargin(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderHorizontalTextMargin());
    }

    private void getARHeaderVerticalTextMargin(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderVerticalTextMargin());
    }

    private void getARHeaderTextFormat(MethodChannel.Result result) {
        result.success(bkdView.config.getArConfig().getHeaderTextFormat());
    }

    private void isMisshaped1DEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().enableMisshaped1D);
    }

    private void isVINRestrictionsEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().enableVINRestrictions);
    }

    private void isUpcEanDeblurEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().upcEanDeblur);
    }

    private void isBarcodeThumbnailOnResultEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getThumbnailOnResulEnabled());
    }

    private void getThresholdBetweenDuplicatesScans(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getThresholdBetweenDuplicatesScans());
    }

    private void getResultConfirmationCount(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getResultConfirmationCount());
    }

    private void getResultConfirmationTimeoutMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getResultConfirmationTimeoutMs());
    }

    private void getResultConfirmationMinDurationMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getResultConfirmationMinDurationMs());
    }

    private void getMulticodeCachingEnabled(MethodChannel.Result methodResult) {
        methodResult.success(BarkoderConfig.IsMulticodeCachingEnabled());
    }

    private void getMulticodeCachingDuration(MethodChannel.Result methodResult) {
        methodResult.success(BarkoderConfig.GetMulticodeCachingDuration());
    }

    private void isDatamatrixDpmModeEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Datamatrix.dpmMode);
    }

    private void isQrDpmModeEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QR.dpmMode);
    }

    private void isQrMultiPartMergeEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QR.multiPartMerge);
    }

    private void isQrMicroDpmModeEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QRMicro.dpmMode);
    }

    private void isIdDocumentMasterChecksumEnabled(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().IDDocument.masterChecksumType.ordinal() == 1);
    }

    private void getScanningIndicatorColorHex(MethodChannel.Result methodResult) {
        String hexColor = String.format("#%08X", bkdView.config.getScanningIndicatorColor());

        methodResult.success(hexColor);
    }

    private void getScanningIndicatorWidth(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getScanningIndicatorWidth());
    }

    private void getScanningIndicatorAnimation(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getScanningIndicatorAnimation());
    }

    private void isScanningIndicatorAlwaysVisible(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isScanningIndicatorAlwaysVisible());
    }

    private void getPowerSavingMode(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getPowerSavingMode());
    }

    private void getDeviceId(MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetDeviceId());
    }

    private void configureBarkoder(String barkoderConfigAsJsonString, MethodChannel.Result methodResult) {
        try {
            JSONObject configAsJson = new JSONObject(barkoderConfigAsJsonString);

            // Its easier for the users to send us hex color from the cross platform

            if (configAsJson.has("roiLineColor")) {
                String colorAsHex = configAsJson.getString("roiLineColor");
                configAsJson.put("roiLineColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("roiOverlayBackgroundColor")) {
                String colorAsHex = configAsJson.getString("roiOverlayBackgroundColor");
                configAsJson.put("roiOverlayBackgroundColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("locationLineColor")) {
                String colorAsHex = configAsJson.getString("locationLineColor");
                configAsJson.put("locationLineColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("scanningIndicatorColor")) {
                String colorAsHex = configAsJson.getString("scanningIndicatorColor");
                configAsJson.put("scanningIndicatorColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("selectedLocationColor")) {
                String colorAsHex = configAsJson.getString("selectedLocationColor");
                configAsJson.put("selectedLocationColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("nonSelectedLocationColor")) {
                String colorAsHex = configAsJson.getString("nonSelectedLocationColor");
                configAsJson.put("nonSelectedLocationColor", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("headerTextColorSelected")) {
                String colorAsHex = configAsJson.getString("headerTextColorSelected");
                configAsJson.put("headerTextColorSelected", Util.hexColorToIntColor(colorAsHex));
            }

            if (configAsJson.has("headerTextColorNonSelected")) {
                String colorAsHex = configAsJson.getString("headerTextColorNonSelected");
                configAsJson.put("headerTextColorNonSelected", Util.hexColorToIntColor(colorAsHex));
            }

            BarkoderHelper.applyJsonToConfig(bkdView.config, configAsJson);

            methodResult.success(null);
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.BARKODER_CONFIG_IS_NOT_VALID, ex.getMessage(), methodResult);
        }
    }

    private void scanImage(String base64image, MethodChannel.Result methodResult) {
        // Decode the base64 image string into a byte array using android.util.Base64
        byte[] imageData = android.util.Base64.decode(base64image, android.util.Base64.DEFAULT);
        if (imageData == null) {
            return; // If decoding fails, exit
        }

        // Create a Bitmap from the decoded byte array
        Bitmap image = BitmapFactory.decodeByteArray(imageData, 0, imageData.length);
        if (image == null) {
            return;
        }

        // The image result is this call's own reply, so it never reaches startScanning's results stream
        BarkoderHelper.scanImage(image, bkdView.config, (results, thumbnails, resultImage) ->
                methodResult.success(Util.barkoderResultsToJsonString(results, thumbnails, resultImage)),
                this.bkdView.getContext());
    }

    private void setLocationCornerRadius(double value, MethodChannel.Result methodResult) {
        bkdView.config.locationCornerRadius = (float) value;

        methodResult.success(null);
    }

    private void setShowFrameCandidates(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.showFrameCandidates(value);

        methodResult.success(null);
    }

    private void setAutoBoostEnabled(boolean value, MethodChannel.Result methodResult) {
        BarkoderConfig.SetAutoBoostEnabled(value);

        methodResult.success(null);
    }

    private void setResultConfirmationResetOnNewBarcodeMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.setResultConfirmationResetOnNewBarcodeMs(value);

        methodResult.success(null);
    }

    private void setScanLayout(String value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().scanLayout = value;

        methodResult.success(null);
    }

    private void setARUseGyroscope(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setUseGyroscope(value);

        methodResult.success(null);
    }

    private void setARHideOutsideScanArea(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setHideOutsideScanArea(value);

        methodResult.success(null);
    }

    private void setARCornerRadius(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().cornerRadius = (float) value;

        methodResult.success(null);
    }

    private void setARScanLayoutAutoAccept(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setScanLayoutAutoAccept(value);

        methodResult.success(null);
    }

    private void setARScanLayoutTextInside(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setScanLayoutTextInside(value);

        methodResult.success(null);
    }

    private void setARLocationTransitionAcceleration(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setLocationTransitionAcceleration((float) value);

        methodResult.success(null);
    }

    private void setARLocationTransitionDeceleration(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().setLocationTransitionDeceleration((float) value);

        methodResult.success(null);
    }

    private void setARAppearDurationMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().appearDurationMs = value;

        methodResult.success(null);
    }

    private void setARAppearStartPercent(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().appearStartPercent = value;

        methodResult.success(null);
    }

    private void setARAppearCurve(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().appearCurve = value;

        methodResult.success(null);
    }

    private void setARRevealMaxSpeedPercent(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().revealMaxSpeedPercent = (float) value;

        methodResult.success(null);
    }

    private void setARGlideMaxJump(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().glideMaxJump = (float) value;

        methodResult.success(null);
    }

    private void setARSkipTrackedRegions(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().skipTrackedRegions = value;

        methodResult.success(null);
    }

    private void setARSkipRefreshMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().skipRefreshMs = value;

        methodResult.success(null);
    }

    private void setARSkipMaxResults(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().skipMaxResults = value;

        methodResult.success(null);
    }

    private void setARSkipMaxSpeedPercent(double value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().skipMaxSpeedPercent = (float) value;

        methodResult.success(null);
    }

    private void setARSkipLookWhileMoving(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().skipLookWhileMoving = value;

        methodResult.success(null);
    }

    private void setARShowSkippedShade(boolean value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().showSkippedShade = value;

        methodResult.success(null);
    }

    private void setARPredictionMaxMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().predictionMaxMs = value;

        methodResult.success(null);
    }

    private void setARDecodingTimeoutMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.getArConfig().decodingTimeoutMs = value;

        methodResult.success(null);
    }

    private void setQrEffort(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QR.effort = value;

        methodResult.success(null);
    }

    private void setQrSmartGrid(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QR.smartGrid = value;

        methodResult.success(null);
    }

    private void setQrDeblur(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().QR.deblur = value;

        methodResult.success(null);
    }

    private void setDatamatrixEffort(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Datamatrix.effort = value;

        methodResult.success(null);
    }

    private void setDatamatrixSmartGrid(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Datamatrix.smartGrid = value;

        methodResult.success(null);
    }

    private void setDatamatrixDeblur(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Datamatrix.deblur = value;

        methodResult.success(null);
    }

    private void setPdf417Effort(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().PDF417.effort = value;

        methodResult.success(null);
    }

    private void setPdf417Deblur(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().PDF417.deblur = value;

        methodResult.success(null);
    }

    private void setAztecSmartGrid(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Aztec.smartGrid = value;

        methodResult.success(null);
    }

    private void setAztecDeblur(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().Aztec.deblur = value;

        methodResult.success(null);
    }

    private void setCode128Deblur(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().code128Deblur = value;

        methodResult.success(null);
    }

    private void setDecodingTimeoutMs(int value, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().decodingTimeoutMs = value;

        methodResult.success(null);
    }

    private void getLocationCornerRadius(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.locationCornerRadius);
    }

    private void getShowFrameCandidates(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.isShowFrameCandidatesEnabled());
    }

    private void isAutoBoostEnabled(MethodChannel.Result methodResult) {
        methodResult.success(BarkoderConfig.IsAutoBoostEnabled());
    }

    private void getResultConfirmationResetOnNewBarcodeMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getResultConfirmationResetOnNewBarcodeMs());
    }

    private void getScanLayout(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().scanLayout);
    }

    private void getARUseGyroscope(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().isUseGyroscope());
    }

    private void getARHideOutsideScanArea(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().isHideOutsideScanArea());
    }

    private void getARCornerRadius(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().cornerRadius);
    }

    private void getARScanLayoutAutoAccept(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().isScanLayoutAutoAccept());
    }

    private void getARScanLayoutTextInside(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().isScanLayoutTextInside());
    }

    private void getARLocationTransitionAcceleration(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().getLocationTransitionAcceleration());
    }

    private void getARLocationTransitionDeceleration(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().getLocationTransitionDeceleration());
    }

    private void getARAppearDurationMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().appearDurationMs);
    }

    private void getARAppearStartPercent(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().appearStartPercent);
    }

    private void getARAppearCurve(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().appearCurve);
    }

    private void getARRevealMaxSpeedPercent(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().revealMaxSpeedPercent);
    }

    private void getARGlideMaxJump(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().glideMaxJump);
    }

    private void getARSkipTrackedRegions(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().skipTrackedRegions);
    }

    private void getARSkipRefreshMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().skipRefreshMs);
    }

    private void getARSkipMaxResults(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().skipMaxResults);
    }

    private void getARSkipMaxSpeedPercent(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().skipMaxSpeedPercent);
    }

    private void getARSkipLookWhileMoving(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().skipLookWhileMoving);
    }

    private void getARShowSkippedShade(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().showSkippedShade);
    }

    private void getARPredictionMaxMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().predictionMaxMs);
    }

    private void getARDecodingTimeoutMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getArConfig().decodingTimeoutMs);
    }

    private void getQrEffort(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QR.effort);
    }

    private void getQrSmartGrid(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QR.smartGrid);
    }

    private void getQrDeblur(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().QR.deblur);
    }

    private void getDatamatrixEffort(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Datamatrix.effort);
    }

    private void getDatamatrixSmartGrid(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Datamatrix.smartGrid);
    }

    private void getDatamatrixDeblur(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Datamatrix.deblur);
    }

    private void getPdf417Effort(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().PDF417.effort);
    }

    private void getPdf417Deblur(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().PDF417.deblur);
    }

    private void getAztecSmartGrid(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Aztec.smartGrid);
    }

    private void getAztecDeblur(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().Aztec.deblur);
    }

    private void getCode128Deblur(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().code128Deblur);
    }

    private void getDecodingTimeoutMs(MethodChannel.Result methodResult) {
        methodResult.success(bkdView.config.getDecoderConfig().decodingTimeoutMs);
    }

    private void checkScanLayout(String layout, MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.CheckScanLayout(layout));
    }

    private void resetScanLayout(MethodChannel.Result methodResult) {
        bkdView.resetScanLayout();

        methodResult.success(null);
    }

    private void acceptScanLayout(MethodChannel.Result methodResult) {
        bkdView.acceptScanLayout();

        methodResult.success(null);
    }

    private void configureScanLayoutButtons(MethodCall call, MethodChannel.Result methodResult) {
        Boolean visible = call.argument("visible");

        // The frame and corner radius come in points; the SDK lays the buttons out in pixels
        float density = bkdView.getResources().getDisplayMetrics().density;
        RectF frame = null;
        Map<String, Object> frameMap = call.argument("frame");
        if (frameMap != null) {
            float x = ((Number) frameMap.get("x")).floatValue();
            float y = ((Number) frameMap.get("y")).floatValue();
            float width = ((Number) frameMap.get("width")).floatValue();
            float height = ((Number) frameMap.get("height")).floatValue();
            frame = new RectF(x * density, y * density, (x + width) * density, (y + height) * density);
        }

        // A null title or icon, and a 0 color, keep the SDK's default
        String[] titles = { call.argument("resetTitle"), call.argument("acceptTitle") };
        Drawable[] icons = { drawableOrNull(call.argument("resetIcon")), drawableOrNull(call.argument("acceptIcon")) };
        int titleColor = colorOrDefault(call.argument("titleColor"));
        int[] colors = {
                colorOrDefault(call.argument("resetColor")),
                colorOrDefault(call.argument("acceptColorWaiting")),
                colorOrDefault(call.argument("acceptColorRequired")),
                colorOrDefault(call.argument("acceptColorComplete"))
        };
        Double cornerRadius = call.argument("cornerRadius");
        float cornerRadiusPixels = cornerRadius != null ? cornerRadius.floatValue() * density : -1f;

        bkdView.configureScanLayoutButtons(visible == null || visible, frame, titles, icons, titleColor, colors, cornerRadiusPixels,
                state -> {
                    if (uiEventsEventSink != null) {
                        uiEventsEventSink.success(Util.scanLayoutStateToJsonString(state));
                    }
                });

        methodResult.success(null);
    }

    private void setRoiExposureMetering(int sizePercent, MethodChannel.Result methodResult) {
        bkdView.setROIExposureMetering(sizePercent);

        methodResult.success(null);
    }

    private void setOcrTextLanguages(List<String> languages, MethodChannel.Result methodResult) {
        bkdView.config.getDecoderConfig().OCRText.languages = languages.toArray(new String[0]);

        methodResult.success(null);
    }

    private void getOcrTextLanguages(MethodChannel.Result methodResult) {
        String[] languages = bkdView.config.getDecoderConfig().OCRText.languages;
        methodResult.success(languages != null ? Arrays.asList(languages) : new ArrayList<String>());
    }

    private void getAvailableTextLanguages(MethodChannel.Result methodResult) {
        String[] languages = Barkoder.GetAvailableTextLanguages();
        methodResult.success(languages != null ? Arrays.asList(languages) : new ArrayList<String>());
    }

    private void addMLModelFile(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.AddMLModelFile(mlModelTypeOf(call.argument("type")), call.argument("path"), call.argument("name"), error);
        methodResult.success(mlModelResult(result, error));
    }

    private void addMLModelData(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.AddMLModelData(mlModelTypeOf(call.argument("type")), call.argument("data"), call.argument("name"), error);
        methodResult.success(mlModelResult(result, error));
    }

    private void addMLModelFolder(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.AddMLModelFolder(mlModelTypeOf(call.argument("type")), call.argument("path"), error);
        methodResult.success(mlModelResult(result, error));
    }

    private void setMLModel(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        Integer index = call.argument("index");
        int result = Barkoder.SetMLModel(mlModelTypeOf(call.argument("type")), index, error);
        methodResult.success(mlModelResult(result, error));
    }

    private void setMLModelByName(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.SetMLModelByName(mlModelTypeOf(call.argument("type")), call.argument("name"), error);
        methodResult.success(mlModelResult(result, error));
    }

    private void getMLModelCount(int type, MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetMLModelCount(mlModelTypeOf(type)));
    }

    private void getMLModelInfo(MethodCall call, MethodChannel.Result methodResult) {
        Integer index = call.argument("index");
        // The SDK gives the model's information as JSON, which Dart decodes; null for a wrong index
        String info = Barkoder.GetMLModelInfo(mlModelTypeOf(call.argument("type")), index);
        methodResult.success(info != null && !info.isEmpty() ? info : null);
    }

    private void getMLModel(int type, MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetMLModel(mlModelTypeOf(type)));
    }

    private void setBarcodeTypeDecodingMethod(Integer barcodeTypeOrdinal, Integer method, MethodChannel.Result methodResult) {
        Barkoder.DecodingMethod decodingMethod = decodingMethodOf(method);
        if (barcodeTypeOrdinal == null) {
            throw new IllegalArgumentException("Missing or invalid argument: type");
        }

        try {
            final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                    bkdView.config.getDecoderConfig());

            if (specificConfig != null) {
                specificConfig.decodingMethod = decodingMethod;
                methodResult.success(null);
            } else {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
            }
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void getBarcodeTypeDecodingMethod(int barcodeTypeOrdinal, MethodChannel.Result methodResult) {
        try {
            final Barkoder.SpecificConfig specificConfig = Util.getSpecificConfigRefFromBarcodeTypeOrdinal(barcodeTypeOrdinal,
                    bkdView.config.getDecoderConfig());

            if (specificConfig != null) {
                methodResult.success(decodingMethodValue(specificConfig.decodingMethod));
            } else {
                sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, null, methodResult);
            }
        } catch (Exception ex) {
            sendErrorResult(BarkoderFlutterErrors.BARCODE_TYPE_NOT_FOUNDED, ex.getMessage(), methodResult);
        }
    }

    private void setCustomOptionString(String option, String value, MethodChannel.Result methodResult) {
        if (option == null || value == null) {
            throw new IllegalArgumentException("Missing or invalid argument: option, value");
        }

        methodResult.success(Barkoder.SetCustomOptionString(bkdView.config.getDecoderConfig(), option, value));
    }

    private void getCustomOptionString(String option, MethodChannel.Result methodResult) {
        if (option == null) {
            throw new IllegalArgumentException("Missing or invalid argument: option");
        }

        String value = Barkoder.GetCustomOptionString(bkdView.config.getDecoderConfig(), option);
        methodResult.success(value != null ? value : "");
    }

    private void setGlobalOption(Integer option, Integer value, MethodChannel.Result methodResult) {
        if (value == null) {
            throw new IllegalArgumentException("Missing or invalid argument: value");
        }

        methodResult.success(Barkoder.SetGlobalOption(globalOptionOf(option), value));
    }

    private void getGlobalOption(int option, MethodChannel.Result methodResult) {
        methodResult.success(Barkoder.GetGlobalOption(globalOptionOf(option)));
    }

    private void addMLModelAsset(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.AddMLModelAsset(bkdView.getContext(), mlModelTypeOf(call.argument("type")),
                flutterAssetKey(call.argument("path")), call.argument("name"), error);
        methodResult.success(mlModelResult(result, error));
    }

    private void addMLModelAssets(MethodCall call, MethodChannel.Result methodResult) {
        StringBuilder error = new StringBuilder();
        int result = Barkoder.AddMLModelAssets(bkdView.getContext(), mlModelTypeOf(call.argument("type")),
                flutterAssetKey(call.argument("path")), error);
        methodResult.success(mlModelResult(result, error));
    }

    // How a 1D barcode type is read, by its number (BarkoderDecodingMethod in Dart)
    private static Barkoder.DecodingMethod decodingMethodOf(Integer value) {
        Barkoder.DecodingMethod[] methods = Barkoder.DecodingMethod.values();
        if (value == null || value < 0 || value >= methods.length) {
            throw new IllegalArgumentException("Missing or invalid argument: method");
        }
        return methods[value];
    }

    private static int decodingMethodValue(Barkoder.DecodingMethod method) {
        return method != null ? method.ordinal() : 0;
    }

    // A global option of the lib by its number (BarkoderGlobalOption in Dart)
    private static int globalOptionOf(Integer value) {
        if (value == null || value < Barkoder.Config.GlobalOption_SetMaximumThreads
                || value > Barkoder.Config.GlobalOption_SetMaximumTotalThreads) {
            throw new IllegalArgumentException("Missing or invalid argument: option");
        }
        return value;
    }

    // A Flutter asset (as in pubspec.yaml), as Flutter packs it in the APK's assets
    private static String flutterAssetKey(String path) {
        if (path == null) {
            throw new IllegalArgumentException("Missing or invalid argument: path");
        }
        return FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(path);
    }

    //endregion Methods

    //region Helper f-ons

    // The ML model type by its number (BarkoderMLModelType's index in Dart)
    private static Barkoder.BKModelType mlModelTypeOf(Integer value) {
        if (value != null) {
            for (Barkoder.BKModelType type : Barkoder.BKModelType.values()) {
                if (type.getValue() == value) {
                    return type;
                }
            }
        }
        throw new IllegalArgumentException("Missing or invalid argument: type");
    }

    // The result of an ML model call: the SDK's number and its error text
    private static Map<String, Object> mlModelResult(int result, StringBuilder error) {
        Map<String, Object> resultMap = new HashMap<>();
        resultMap.put("result", result);
        resultMap.put("error", error.toString());
        return resultMap;
    }

    // A hex color, or 0 (the SDK's default) when it's missing or not a color
    private static int colorOrDefault(String hexColor) {
        Integer color = Util.hexColorToIntColorOrNull(hexColor);
        return color != null ? color : 0;
    }

    private Drawable drawableOrNull(String base64) {
        Bitmap bitmap = Util.decodeBase64BitmapOrNull(base64);
        return bitmap != null ? new BitmapDrawable(bkdView.getResources(), bitmap) : null;
    }

    private void configureBarkoderView(Context context, Map<String, Object> creationParams) {
        bkdView.config = createConfig(context, creationParams);
    }

    private BarkoderConfig createConfig(Context context, Map<String, Object> creationParams) {
        // Its required
        @SuppressWarnings("ConstantConditions")
        String licenseKey = creationParams.get(LICENSE_PARAM_KEY).toString();

        return new BarkoderConfig(context, licenseKey, licenseCheckResult -> {
            BarkoderLog.i(TAG, "License Info: " + Barkoder.GetLicenseInfo());
        });
    }

    private void sendErrorResult(BarkoderFlutterErrors error, String message, MethodChannel.Result result) {
        result.error(error.getErrorCode(), error.getErrorMessage()
                + (message != null ? message : ""), null);
    }

    //endregion Helper f-ons
}
