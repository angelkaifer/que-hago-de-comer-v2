package io.github.angelkaifer.que_hago_de_comer

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Actividad principal. Recibe lo que se comparte con la app (un enlace, un
 * texto, un PDF o fotos) y se lo pasa a Dart por el canal
 * `quehagodecomer/compartir`.
 *
 * Los ficheros se copian a la caché de la app y se envían como
 * `archivo:` seguido de las rutas, una por línea.
 */
class MainActivity : FlutterActivity() {
    private var pendiente: String? = null
    private var canal: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendiente = compartidoEn(intent)
        canal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL).also {
            it.setMethodCallHandler { llamada, resultado ->
                if (llamada.method == "pendiente") {
                    resultado.success(pendiente)
                    pendiente = null
                } else {
                    resultado.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        compartidoEn(intent)?.let { canal?.invokeMethod("compartido", it) }
    }

    private fun compartidoEn(intent: Intent?): String? {
        if (intent == null) return null
        val uris: List<Uri> = when (intent.action) {
            Intent.ACTION_SEND -> listOfNotNull(flujo(intent))
            Intent.ACTION_SEND_MULTIPLE -> flujos(intent)
            else -> return null
        }
        if (uris.isEmpty()) return intent.getStringExtra(Intent.EXTRA_TEXT)
        val rutas = uris.mapNotNull { copiar(it) }
        return if (rutas.isEmpty()) null else "archivo:" + rutas.joinToString("\n")
    }

    @Suppress("DEPRECATION")
    private fun flujo(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        }

    @Suppress("DEPRECATION")
    private fun flujos(intent: Intent): List<Uri> =
        (if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
        }) ?: emptyList()

    /** Copia el contenido compartido a la caché y devuelve su ruta. */
    private fun copiar(uri: Uri): String? = try {
        val carpeta = File(cacheDir, "compartido").apply { mkdirs() }
        val nombre = nombreDe(uri).replace(Regex("[^A-Za-z0-9._-]"), "_")
        val destino = File(carpeta, "${System.currentTimeMillis()}_$nombre")
        contentResolver.openInputStream(uri)?.use { entrada ->
            destino.outputStream().use { salida -> entrada.copyTo(salida) }
        }
        destino.absolutePath
    } catch (e: Exception) {
        null
    }

    private fun nombreDe(uri: Uri): String {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { c -> if (c.moveToFirst()) c.getString(0)?.let { return it } }
        val tipo = contentResolver.getType(uri) ?: ""
        return when {
            tipo == "application/pdf" -> "documento.pdf"
            tipo.startsWith("image/") -> "foto." + tipo.substringAfter("/")
            else -> "texto.txt"
        }
    }

    private companion object {
        const val CANAL = "quehagodecomer/compartir"
    }
}
