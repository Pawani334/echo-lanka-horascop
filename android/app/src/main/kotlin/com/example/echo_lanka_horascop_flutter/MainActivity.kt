package com.example.echo_lanka_horascop_flutter

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.Dialog
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Base64
import android.view.View
import android.view.ViewGroup
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.AdSize
import com.google.android.gms.ads.AdView
import com.google.android.gms.ads.MobileAds
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private var pendingImageResult: MethodChannel.Result? = null
    private var pendingPermResult: MethodChannel.Result? = null

    companion object {
        private const val REQ_CAMERA_CAPTURE = 1001
        private const val REQ_GALLERY_PICK = 1002
        private const val REQ_CAMERA_PERM = 2001
        private const val REQ_NOTIF_PERM = 2002
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            try {
                MobileAds.initialize(this) {}
            } catch (_: Throwable) {}
        }
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "echo_lanka/adsterra_banner",
            AdsterraBannerViewFactory()
        )
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "echo_lanka/admob_banner",
            AdMobBannerViewFactory()
        )
        val payChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "echo_lanka/payhere")
        payChannel.setMethodCallHandler { call, result ->
            if (call.method == "openCheckout") {
                val url = call.argument<String>("url") ?: "https://sandbox.payhere.lk/pay/o31e33951"
                PayHereCheckoutHelper.open(this, payChannel, url)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "echo_lanka/payhere_button",
            PayHereButtonViewFactory(this, payChannel)
        )
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "echo_lanka/launcher")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url != null) {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.error("INVALID_URL", "URL is null", null)
                        }
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
                                result.success(true)
                            } else {
                                pendingPermResult = result
                                ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQ_NOTIF_PERM)
                            }
                        } else {
                            result.success(true)
                        }
                    }
                    "requestCameraPermission" -> {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
                            result.success(true)
                        } else {
                            pendingPermResult = result
                            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.CAMERA), REQ_CAMERA_PERM)
                        }
                    }
                    "pickImageCamera" -> {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
                            pendingImageResult = result
                            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.CAMERA), REQ_CAMERA_PERM)
                        } else {
                            pendingImageResult = result
                            launchCamera()
                        }
                    }
                    "pickImageGallery" -> {
                        pendingImageResult = result
                        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                            type = "image/*"
                            addCategory(Intent.CATEGORY_OPENABLE)
                        }
                        startActivityForResult(Intent.createChooser(intent, "Select Kendara Photo"), REQ_GALLERY_PICK)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun launchCamera() {
        try {
            val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
            startActivityForResult(intent, REQ_CAMERA_CAPTURE)
        } catch (e: Exception) {
            pendingImageResult?.error("CAMERA_ERR", e.message, null)
            pendingImageResult = null
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (requestCode == REQ_CAMERA_PERM) {
            if (pendingImageResult != null) {
                if (granted) {
                    launchCamera()
                } else {
                    pendingImageResult?.success(null)
                    pendingImageResult = null
                }
            } else {
                pendingPermResult?.success(granted)
                pendingPermResult = null
            }
        } else if (requestCode == REQ_NOTIF_PERM) {
            pendingPermResult?.success(granted)
            pendingPermResult = null
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val res = pendingImageResult ?: return
        pendingImageResult = null

        if (resultCode != Activity.RESULT_OK || data == null) {
            res.success(null)
            return
        }

        try {
            if (requestCode == REQ_CAMERA_CAPTURE) {
                @Suppress("DEPRECATION")
                val bitmap = data.extras?.get("data") as? Bitmap
                if (bitmap != null) {
                    val baos = ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.JPEG, 88, baos)
                    val b64 = Base64.encodeToString(baos.toByteArray(), Base64.NO_WRAP)
                    res.success(mapOf("name" to "kendara_camera_scan.jpg", "dataUrl" to "data:image/jpeg;base64,$b64"))
                } else {
                    res.success(null)
                }
            } else if (requestCode == REQ_GALLERY_PICK) {
                val uri = data.data
                if (uri != null) {
                    val input = contentResolver.openInputStream(uri)
                    val bmp = BitmapFactory.decodeStream(input)
                    input?.close()
                    if (bmp != null) {
                        val baos = ByteArrayOutputStream()
                        bmp.compress(Bitmap.CompressFormat.JPEG, 85, baos)
                        val b64 = Base64.encodeToString(baos.toByteArray(), Base64.NO_WRAP)
                        res.success(mapOf("name" to "kendara_gallery_scan.jpg", "dataUrl" to "data:image/jpeg;base64,$b64"))
                    } else {
                        res.success(null)
                    }
                } else {
                    res.success(null)
                }
            } else {
                res.success(null)
            }
        } catch (e: Exception) {
            res.success(null)
        }
    }
}

class AdsterraBannerViewFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        return AdsterraBannerPlatformView(context)
    }
}

@SuppressLint("SetJavaScriptEnabled")
class AdsterraBannerPlatformView(context: Context) : PlatformView {
    private val container: android.widget.FrameLayout = android.widget.FrameLayout(context)
    private var webView: WebView? = null

    init {
        try {
            val wv = WebView(context).apply {
                setBackgroundColor(Color.TRANSPARENT)
                settings.javaScriptEnabled = true
                settings.domStorageEnabled = true
                settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
                webViewClient = object : WebViewClient() {
                    override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                        val url = request?.url?.toString() ?: return false
                        if (url.startsWith("http://") || url.startsWith("https://")) {
                            if (!url.contains("bauval.org") && !url.contains("pawani334.github.io")) {
                                try {
                                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    context.startActivity(intent)
                                    return true
                                } catch (_: Exception) {}
                            }
                        }
                        return false
                    }
                }
                val html = """
                    <!DOCTYPE html>
                    <html>
                    <head>
                      <meta name="viewport" content="width=device-width, initial-scale=1.0">
                      <script data-cfasync="false" src="https://bauval.org/14/d73776293a910f4363ce6672eb461d7c"></script>
                    </head>
                    <body style="margin:0;padding:0;background:transparent;display:flex;justify-content:center;align-items:center;">
                      <script>
                        atOptions = {
                          'key' : '4545cb7cf7c81b17eac0122aed86c562',
                          'format' : 'iframe',
                          'height' : 300,
                          'width' : 160,
                          'params' : {}
                        };
                      </script>
                      <script data-cfasync="false" src="https://bauval.org/22/4545cb7cf7c81b17eac0122aed86c562"></script>
                    </body>
                    </html>
                """.trimIndent()
                loadDataWithBaseURL("https://pawani334.github.io/echo-lanka-horascop/", html, "text/html", "utf-8", null)
            }
            webView = wv
            container.addView(wv)
        } catch (_: Throwable) {}
    }

    override fun getView(): View = container

    override fun dispose() {
        try {
            webView?.destroy()
        } catch (_: Throwable) {}
    }
}

class AdMobBannerViewFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        return AdMobBannerPlatformView(context)
    }
}

class AdMobBannerPlatformView(context: Context) : PlatformView {
    private val container: android.widget.FrameLayout = android.widget.FrameLayout(context)
    private var adView: AdView? = null

    init {
        try {
            val av = AdView(context).apply {
                setAdSize(AdSize.BANNER)
                adUnitId = "ca-app-pub-1307573715531928/2832282396"
                loadAd(AdRequest.Builder().build())
            }
            adView = av
            container.addView(av)
        } catch (_: Throwable) {}
    }

    override fun getView(): View = container

    override fun dispose() {
        try {
            adView?.destroy()
        } catch (_: Throwable) {}
    }
}

object PayHereCheckoutHelper {
    @SuppressLint("SetJavaScriptEnabled")
    fun open(activity: Activity, payChannel: MethodChannel, checkoutUrl: String) {
        activity.runOnUiThread {
            val dialog = Dialog(activity, android.R.style.Theme_Black_NoTitleBar_Fullscreen)
            val root = android.widget.LinearLayout(activity).apply {
                orientation = android.widget.LinearLayout.VERTICAL
                setBackgroundColor(Color.parseColor("#0B0E1D"))
            }
            val topBar = android.widget.LinearLayout(activity).apply {
                orientation = android.widget.LinearLayout.HORIZONTAL
                setBackgroundColor(Color.parseColor("#101730"))
                setPadding(24, 18, 24, 18)
                gravity = android.view.Gravity.CENTER_VERTICAL
            }
            val title = android.widget.TextView(activity).apply {
                text = "PayHere Secure Payment — Rs. 400.00"
                setTextColor(Color.parseColor("#FDE68A"))
                textSize = 15f
                layoutParams = android.widget.LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            }
            val closeBtn = android.widget.Button(activity).apply {
                text = "✕"
                setTextColor(Color.WHITE)
                setBackgroundColor(Color.TRANSPARENT)
                setOnClickListener { dialog.dismiss() }
            }
            topBar.addView(title)
            topBar.addView(closeBtn)

            val dlgWebView = WebView(activity).apply {
                layoutParams = android.widget.LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f)
                settings.javaScriptEnabled = true
                settings.domStorageEnabled = true
                settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
                settings.setSupportMultipleWindows(true)
                webChromeClient = WebChromeClient()
                webViewClient = object : WebViewClient() {
                    private fun isSuccessUrl(url: String?): Boolean {
                        if (url == null) return false
                        return url.contains("status_code=2") ||
                            url.contains("payhere=success") ||
                            url.contains("pawani334.github.io") ||
                            url.contains("pawani281334.github.io") ||
                            url.contains("/pay/success")
                    }

                    override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                        val url = request?.url?.toString()
                        if (isSuccessUrl(url)) {
                            dialog.dismiss()
                            payChannel.invokeMethod("onPaymentCompleted", null)
                            return true
                        }
                        return false
                    }

                    override fun onPageFinished(view: WebView?, url: String?) {
                        super.onPageFinished(view, url)
                        if (isSuccessUrl(url)) {
                            dialog.dismiss()
                            payChannel.invokeMethod("onPaymentCompleted", null)
                        }
                    }
                }
                loadUrl(checkoutUrl)
            }
            root.addView(topBar)
            root.addView(dlgWebView)
            dialog.setContentView(
                root,
                ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
            )
            dialog.show()
        }
    }
}

class PayHereButtonViewFactory(
    private val activity: Activity,
    private val payChannel: MethodChannel
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        return PayHereButtonPlatformView(activity, payChannel)
    }
}

@SuppressLint("SetJavaScriptEnabled")
class PayHereButtonPlatformView(
    private val activity: Activity,
    private val payChannel: MethodChannel
) : PlatformView {

    inner class PayHereJsBridge(private val dialogToClose: Dialog?) {
        @JavascriptInterface
        fun onCompleted() {
            activity.runOnUiThread {
                dialogToClose?.dismiss()
                payChannel.invokeMethod("onPaymentCompleted", null)
            }
        }
    }

    private fun openCheckoutDialog(checkoutUrl: String) {
        activity.runOnUiThread {
            val dialog = Dialog(activity, android.R.style.Theme_Black_NoTitleBar_Fullscreen)
            val dlgWebView = WebView(activity).apply {
                settings.javaScriptEnabled = true
                settings.domStorageEnabled = true
                settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
                settings.setSupportMultipleWindows(true)
                addJavascriptInterface(PayHereJsBridge(dialog), "EchoPayHereBridge")
                webChromeClient = WebChromeClient()
                webViewClient = object : WebViewClient() {
                    override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                        val url = request?.url?.toString() ?: return false
                        if (url.contains("status_code=2") ||
                            url.contains("payhere=success") ||
                            url.contains("pawani334.github.io/echo-lanka-horascop")
                        ) {
                            dialog.dismiss()
                            payChannel.invokeMethod("onPaymentCompleted", null)
                            return true
                        }
                        return false
                    }

                    override fun onPageFinished(view: WebView?, url: String?) {
                        super.onPageFinished(view, url)
                        if (url != null && (url.contains("status_code=2") || url.contains("payhere=success"))) {
                            dialog.dismiss()
                            payChannel.invokeMethod("onPaymentCompleted", null)
                            return
                        }
                        view?.evaluateJavascript(
                            """
                            (function() {
                              if (window.payhere) {
                                var prev = window.payhere.onCompleted;
                                window.payhere.onCompleted = function(orderId) {
                                  if (typeof prev === 'function') prev(orderId);
                                  if (window.EchoPayHereBridge) EchoPayHereBridge.onCompleted();
                                };
                              }
                            })();
                            """.trimIndent(),
                            null
                        )
                    }
                }
                loadUrl(checkoutUrl)
            }
            dialog.setContentView(
                dlgWebView,
                ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
            )
            dialog.show()
        }
    }

    private val webView: WebView = WebView(activity).apply {
        setBackgroundColor(Color.TRANSPARENT)
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        settings.mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
        settings.setSupportMultipleWindows(true)
        addJavascriptInterface(PayHereJsBridge(null), "EchoPayHereBridge")
        webChromeClient = object : WebChromeClient() {
            override fun onCreateWindow(
                view: WebView?,
                isDialog: Boolean,
                isUserGesture: Boolean,
                resultMsg: android.os.Message?
            ): Boolean {
                val transport = resultMsg?.obj as? WebView.WebViewTransport ?: return false
                val tempWebView = WebView(activity)
                tempWebView.webViewClient = object : WebViewClient() {
                    override fun shouldOverrideUrlLoading(v: WebView?, req: WebResourceRequest?): Boolean {
                        val targetUrl = req?.url?.toString() ?: return false
                        openCheckoutDialog(targetUrl)
                        return true
                    }
                }
                transport.webView = tempWebView
                resultMsg.sendToTarget()
                return true
            }
        }
        webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                val url = request?.url?.toString() ?: return false
                if (url.startsWith("https://sandbox.payhere.lk") || url.startsWith("https://www.payhere.lk")) {
                    openCheckoutDialog(url)
                    return true
                }
                return false
            }
        }
        val html = """
            <!DOCTYPE html>
            <html>
            <head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
            <body style="margin:0;padding:8px 0;background:transparent;display:flex;justify-content:center;align-items:center;">
              <div id="payhere-form" data-pay-id="o31e33951" data-type="SANDBOX" data-merchant-id="1240234"></div>
              <script src="https://sandbox.payhere.lk/payhere.pay.button.js" id="payhere-button"></script>
              <script>
                (function hookPayHere() {
                  if (window.payhere) {
                    var prev = window.payhere.onCompleted;
                    window.payhere.onCompleted = function(orderId) {
                      if (typeof prev === 'function') prev(orderId);
                      if (window.EchoPayHereBridge) EchoPayHereBridge.onCompleted();
                    };
                  } else {
                    setTimeout(hookPayHere, 400);
                  }
                })();
              </script>
            </body>
            </html>
        """.trimIndent()
        loadDataWithBaseURL("https://pawani334.github.io/echo-lanka-horascop/", html, "text/html", "utf-8", null)
    }

    override fun getView(): View = webView

    override fun dispose() {
        webView.destroy()
    }
}
