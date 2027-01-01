# Sentry Android Replay référence Compose / Window Extensions optionnels
# (app Flutter sans Compose — voir missing_rules.txt généré par R8).
-dontwarn androidx.compose.**
-dontwarn androidx.window.extensions.**
-dontwarn androidx.window.sidecar.**

# flutter_local_notifications enregistre les rappels programmés avec Gson : sans
# ces règles, R8 retire les types génériques et la relecture échoue.
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
