package com.example.cepal_vid_mobile

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageFormat
import android.graphics.Matrix
import android.graphics.Rect
import android.hardware.camera2.*
import android.media.ImageReader
import android.net.Uri
import android.os.Handler
import android.os.HandlerThread
import android.provider.MediaStore
import android.util.Base64
import android.view.Surface
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "cepal.vidsana/camera"
    private val REQ_CAMERA_PERMISSION = 2001
    private val REQ_PICK_IMAGE = 2002

    private var surfaceEntry: TextureRegistry.SurfaceTextureEntry? = null
    private var cameraDevice: CameraDevice? = null
    private var captureSession: CameraCaptureSession? = null
    private var previewRequestBuilder: CaptureRequest.Builder? = null
    private var imageReader: ImageReader? = null
    private var backgroundThread: HandlerThread? = null
    private var backgroundHandler: Handler? = null

    private var cameraId: String? = null
    private var sensorOrientation: Int = 90
    private var activeArraySize: Rect? = null
    private var currentFlashMode: String = "off"
    private var currentZoomLevel: Float = 1.0f
    private var latestJpegBytes: ByteArray? = null

    private var pendingInitResult: MethodChannel.Result? = null
    private var pendingGalleryResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
                when (call.method) {
                    "initCamera" -> {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingInitResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.CAMERA),
                                REQ_CAMERA_PERMISSION
                            )
                        } else {
                            startCameraPreview(flutterEngine, result)
                        }
                    }
                    "setFlash" -> {
                        val mode = call.argument<String>("mode") ?: "off"
                        currentFlashMode = mode
                        applyFlashAndZoom()
                        result.success(true)
                    }
                    "setZoom" -> {
                        val zoom = call.argument<Double>("zoom")?.toFloat() ?: 1.0f
                        currentZoomLevel = zoom.coerceIn(1.0f, 4.0f)
                        applyFlashAndZoom()
                        result.success(true)
                    }
                    "capturePhoto" -> {
                        captureCurrentFrame(result)
                    }
                    "pickFromGallery" -> {
                        pendingGalleryResult = result
                        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                            type = "image/*"
                            addCategory(Intent.CATEGORY_OPENABLE)
                        }
                        startActivityForResult(
                            Intent.createChooser(intent, "Seleccionar foto de hoja de vid"),
                            REQ_PICK_IMAGE
                        )
                    }
                    "disposeCamera" -> {
                        closeCamera()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_CAMERA_PERMISSION) {
            val res = pendingInitResult
            pendingInitResult = null
            if (res != null) {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    flutterEngine?.let { startCameraPreview(it, res) }
                } else {
                    res.error("PERMISSION_DENIED", "Permiso de cámara denegado por el usuario", null)
                }
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_PICK_IMAGE) {
            val res = pendingGalleryResult
            pendingGalleryResult = null
            if (res == null) return

            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                try {
                    val uri: Uri = data.data!!
                    val inputStream = contentResolver.openInputStream(uri)
                    val rawBitmap = BitmapFactory.decodeStream(inputStream)
                    inputStream?.close()
                    if (rawBitmap != null) {
                        val base64 = bitmapToResizedBase64(rawBitmap, 512, 0)
                        res.success(mapOf("base64" to base64))
                    } else {
                        res.error("DECODE_ERROR", "No se pudo decodificar la imagen seleccionada", null)
                    }
                } catch (e: Exception) {
                    res.error("GALLERY_ERROR", e.message ?: "Error al leer imagen de galería", null)
                }
            } else {
                res.success(null)
            }
        }
    }

    private fun startBackgroundThread() {
        if (backgroundThread == null) {
            backgroundThread = HandlerThread("CepalCamera2Thread").also {
                it.start()
                backgroundHandler = Handler(it.looper)
            }
        }
    }

    private fun startCameraPreview(flutterEngine: FlutterEngine, result: MethodChannel.Result) {
        try {
            startBackgroundThread()
            val manager = getSystemService(Context.CAMERA_SERVICE) as CameraManager

            // Si ya está abierta la cámara, retornar la textura activa
            if (cameraDevice != null && surfaceEntry != null) {
                result.success(
                    mapOf(
                        "textureId" to surfaceEntry!!.id(),
                        "sensorOrientation" to sensorOrientation
                    )
                )
                return
            }

            var selectedId: String? = null
            for (id in manager.cameraIdList) {
                val chars = manager.getCameraCharacteristics(id)
                val facing = chars.get(CameraCharacteristics.LENS_FACING)
                if (facing == CameraCharacteristics.LENS_FACING_BACK) {
                    selectedId = id
                    sensorOrientation = chars.get(CameraCharacteristics.SENSOR_ORIENTATION) ?: 90
                    activeArraySize = chars.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE)
                    break
                }
            }
            if (selectedId == null && manager.cameraIdList.isNotEmpty()) {
                selectedId = manager.cameraIdList[0]
            }
            if (selectedId == null) {
                result.error("NO_CAMERA", "No se encontró cámara en el dispositivo", null)
                return
            }
            cameraId = selectedId

            val previewWidth = 1280
            val previewHeight = 720

            if (surfaceEntry == null) {
                surfaceEntry = flutterEngine.renderer.createSurfaceTexture()
            }
            val surfaceTexture = surfaceEntry!!.surfaceTexture()
            surfaceTexture.setDefaultBufferSize(previewWidth, previewHeight)
            val previewSurface = Surface(surfaceTexture)

            imageReader?.close()
            imageReader = ImageReader.newInstance(previewWidth, previewHeight, ImageFormat.JPEG, 2).apply {
                setOnImageAvailableListener({ reader ->
                    val img = reader.acquireLatestImage()
                    if (img != null) {
                        try {
                            val buffer = img.planes[0].buffer
                            val bytes = ByteArray(buffer.remaining())
                            buffer.get(bytes)
                            latestJpegBytes = bytes
                        } catch (_: Exception) {
                        } finally {
                            img.close()
                        }
                    }
                }, backgroundHandler)
            }

            if (ActivityCompat.checkSelfPermission(this, Manifest.permission.CAMERA)
                != PackageManager.PERMISSION_GRANTED
            ) {
                result.error("PERMISSION_DENIED", "Sin permiso de cámara", null)
                return
            }

            manager.openCamera(
                selectedId,
                object : CameraDevice.StateCallback() {
                    override fun onOpened(camera: CameraDevice) {
                        cameraDevice = camera
                        try {
                            val readerSurface = imageReader!!.surface
                            val builder = camera.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW)
                            builder.addTarget(previewSurface)
                            builder.addTarget(readerSurface)
                            builder.set(
                                CaptureRequest.CONTROL_AF_MODE,
                                CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE
                            )
                            previewRequestBuilder = builder

                            camera.createCaptureSession(
                                listOf(previewSurface, readerSurface),
                                object : CameraCaptureSession.StateCallback() {
                                    override fun onConfigured(session: CameraCaptureSession) {
                                        captureSession = session
                                        applyFlashAndZoom()
                                        runOnUiThread {
                                            result.success(
                                                mapOf(
                                                    "textureId" to surfaceEntry!!.id(),
                                                    "sensorOrientation" to sensorOrientation
                                                )
                                            )
                                        }
                                    }

                                    override fun onConfigureFailed(session: CameraCaptureSession) {
                                        runOnUiThread {
                                            result.error("CONFIG_FAILED", "Error al configurar sesión de cámara", null)
                                        }
                                    }
                                },
                                backgroundHandler
                            )
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("SESSION_ERROR", e.message, null)
                            }
                        }
                    }

                    override fun onDisconnected(camera: CameraDevice) {
                        camera.close()
                        cameraDevice = null
                    }

                    override fun onError(camera: CameraDevice, error: Int) {
                        camera.close()
                        cameraDevice = null
                    }
                },
                backgroundHandler
            )
        } catch (e: Exception) {
            result.error("INIT_ERROR", e.message, null)
        }
    }

    private fun applyFlashAndZoom() {
        val builder = previewRequestBuilder ?: return
        val session = captureSession ?: return
        try {
            when (currentFlashMode) {
                "on" -> {
                    builder.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
                    builder.set(CaptureRequest.FLASH_MODE, CaptureRequest.FLASH_MODE_TORCH)
                }
                "auto" -> {
                    builder.set(
                        CaptureRequest.CONTROL_AE_MODE,
                        CaptureRequest.CONTROL_AE_MODE_ON_AUTO_FLASH
                    )
                    builder.set(CaptureRequest.FLASH_MODE, CaptureRequest.FLASH_MODE_OFF)
                }
                else -> {
                    builder.set(CaptureRequest.CONTROL_AE_MODE, CaptureRequest.CONTROL_AE_MODE_ON)
                    builder.set(CaptureRequest.FLASH_MODE, CaptureRequest.FLASH_MODE_OFF)
                }
            }

            val rect = activeArraySize
            if (rect != null && currentZoomLevel > 1.0f) {
                val centerX = rect.centerX()
                val centerY = rect.centerY()
                val halfW = (rect.width() / (2.0f * currentZoomLevel)).toInt()
                val halfH = (rect.height() / (2.0f * currentZoomLevel)).toInt()
                val crop = Rect(centerX - halfW, centerY - halfH, centerX + halfW, centerY + halfH)
                builder.set(CaptureRequest.SCALER_CROP_REGION, crop)
            } else if (rect != null) {
                builder.set(CaptureRequest.SCALER_CROP_REGION, rect)
            }

            session.setRepeatingRequest(builder.build(), null, backgroundHandler)
        } catch (_: Exception) {
        }
    }

    private fun captureCurrentFrame(result: MethodChannel.Result) {
        try {
            val rawBytes = latestJpegBytes
            if (rawBytes == null || rawBytes.isEmpty()) {
                result.error("NO_FRAME", "El sensor de cámara aún se está estabilizando, intenta de nuevo", null)
                return
            }
            val bitmap = BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size)
            if (bitmap == null) {
                result.error("DECODE_ERROR", "No se pudo procesar el fotograma capturado", null)
                return
            }
            val base64 = bitmapToResizedBase64(bitmap, 512, sensorOrientation)
            result.success(mapOf("base64" to base64))
        } catch (e: Exception) {
            result.error("CAPTURE_ERROR", e.message, null)
        }
    }

    private fun bitmapToResizedBase64(source: Bitmap, maxDimension: Int, rotationDegrees: Int): String {
        val matrix = Matrix()
        if (rotationDegrees != 0) {
            matrix.postRotate(rotationDegrees.toFloat())
        }
        val rotated = if (rotationDegrees != 0) {
            Bitmap.createBitmap(source, 0, 0, source.width, source.height, matrix, true)
        } else {
            source
        }

        val w = rotated.width
        val h = rotated.height
        val scale = if (w > h && w > maxDimension) {
            maxDimension.toFloat() / w.toFloat()
        } else if (h >= w && h > maxDimension) {
            maxDimension.toFloat() / h.toFloat()
        } else {
            1.0f
        }

        val targetW = (w * scale).toInt().coerceAtLeast(1)
        val targetH = (h * scale).toInt().coerceAtLeast(1)
        val resized = if (scale < 1.0f) {
            Bitmap.createScaledBitmap(rotated, targetW, targetH, true)
        } else {
            rotated
        }

        val out = ByteArrayOutputStream()
        resized.compress(Bitmap.CompressFormat.JPEG, 78, out)
        val jpegBytes = out.toByteArray()
        val b64 = Base64.encodeToString(jpegBytes, Base64.NO_WRAP)
        return "data:image/jpeg;base64,$b64"
    }

    private fun closeCamera() {
        try {
            captureSession?.close()
            captureSession = null
            cameraDevice?.close()
            cameraDevice = null
            imageReader?.close()
            imageReader = null
        } catch (_: Exception) {
        }
    }

    override fun onDestroy() {
        closeCamera()
        surfaceEntry?.release()
        surfaceEntry = null
        backgroundThread?.quitSafely()
        backgroundThread = null
        backgroundHandler = null
        super.onDestroy()
    }
}
