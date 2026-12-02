plugins { id("com.android.application") }

// İmza bilgileri yalnızca CI gizli değişkenlerinden okunur (repoda anahtar tutulmaz).
val anahtarDosyasi = System.getenv("ANDROID_KEYSTORE_PATH")

android {
    namespace = "com.anduv.geceufku"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.anduv.geceufku"
        minSdk = 33          // Watch Face Format: Wear OS 4+
        targetSdk = 35
        versionCode = (System.getenv("VERSION_CODE") ?: "1").toInt()
        versionName = "1.0.0"
    }
    signingConfigs {
        if (anahtarDosyasi != null) {
            create("yayin") {
                storeFile = file(anahtarDosyasi)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }
    buildTypes {
        release {
            isMinifyEnabled = false
            if (anahtarDosyasi != null) signingConfig = signingConfigs.getByName("yayin")
        }
    }
}
