package id.ac.jelajahriau.jelajah_riau

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * MainActivity Jelajah Riau:
 * 1. Channel penyimpanan terenkripsi AndroidKeyStore (AES-256-GCM) untuk session token
 *    tanpa menambah dependency native eksternal dan tanpa pernah menyimpan password.
 * 2. Channel deep link callback (`jelajahriau://auth/callback?ott=...`) untuk menyelesaikan
 *    alur Google OAuth Android secara aman melalui pertukaran one-time token.
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val SECURE_CHANNEL = "id.ac.jelajahriau.jelajah_riau/secure_storage"
        private const val AUTH_CALLBACK_CHANNEL = "id.ac.jelajahriau.jelajah_riau/auth_callback"
        private const val PREFS_NAME = "jelajah_riau_secure_prefs"
        private const val KEY_ALIAS = "jelajah_riau_session_aes_key"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val GCM_TAG_BITS = 128
        private const val IV_SEPARATOR = ":"
    }

    private var authCallbackChannel: MethodChannel? = null
    private var pendingAuthCallbackUri: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureAuthCallbackIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureAuthCallbackIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "write" -> {
                            val key = call.argument<String>("key")
                            val value = call.argument<String>("value")
                            if (key.isNullOrEmpty() || value == null) {
                                result.error("INVALID_ARGS", "Key dan value wajib diisi.", null)
                            } else {
                                writeEncrypted(key, value)
                                result.success(true)
                            }
                        }
                        "read" -> {
                            val key = call.argument<String>("key")
                            if (key.isNullOrEmpty()) {
                                result.error("INVALID_ARGS", "Key wajib diisi.", null)
                            } else {
                                result.success(readEncrypted(key))
                            }
                        }
                        "delete" -> {
                            val key = call.argument<String>("key")
                            if (key.isNullOrEmpty()) {
                                result.error("INVALID_ARGS", "Key wajib diisi.", null)
                            } else {
                                prefs().edit().remove(key).apply()
                                result.success(true)
                            }
                        }
                        "clear" -> {
                            prefs().edit().clear().apply()
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    // Jangan pernah membocorkan detail ciphertext/token ke pesan error.
                    result.error("SECURE_STORAGE_ERROR", "Gagal mengakses penyimpanan aman.", null)
                }
            }

        authCallbackChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUTH_CALLBACK_CHANNEL
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialUri" -> {
                        val uri = pendingAuthCallbackUri
                        pendingAuthCallbackUri = null
                        result.success(uri)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun captureAuthCallbackIntent(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme == "jelajahriau" && data.host == "auth" && data.path?.startsWith("/callback") == true) {
            val uriString = data.toString()
            val channel = authCallbackChannel
            if (channel != null) {
                channel.invokeMethod("onCallbackUri", uriString)
            } else {
                pendingAuthCallbackUri = uriString
            }
        }
    }

    private fun prefs() = applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private fun getOrCreateSecretKey(): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        val existing = keyStore.getKey(KEY_ALIAS, null) as? SecretKey
        if (existing != null) return existing

        val keyGenerator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        val spec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }

    private fun writeEncrypted(key: String, plainText: String) {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateSecretKey())
        val iv = Base64.encodeToString(cipher.iv, Base64.NO_WRAP)
        val encrypted = Base64.encodeToString(
            cipher.doFinal(plainText.toByteArray(Charsets.UTF_8)),
            Base64.NO_WRAP
        )
        prefs().edit().putString(key, "$iv$IV_SEPARATOR$encrypted").apply()
    }

    private fun readEncrypted(key: String): String? {
        val stored = prefs().getString(key, null) ?: return null
        val parts = stored.split(IV_SEPARATOR)
        if (parts.size != 2) return null
        val iv = Base64.decode(parts[0], Base64.NO_WRAP)
        val cipherBytes = Base64.decode(parts[1], Base64.NO_WRAP)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateSecretKey(), GCMParameterSpec(GCM_TAG_BITS, iv))
        return String(cipher.doFinal(cipherBytes), Charsets.UTF_8)
    }
}
