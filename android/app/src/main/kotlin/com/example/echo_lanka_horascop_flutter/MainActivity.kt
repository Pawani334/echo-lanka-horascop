package com.example.echo_lanka_horascop_flutter

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Base64
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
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
