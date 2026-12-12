# Add project specific ProGuard rules here.
# Keep Kotlin serialization
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt

-keepclassmembers class kotlinx.serialization.json.** {
    *** Companion;
}
-keepclasseswithmembers class kotlinx.serialization.json.** {
    kotlinx.serialization.KSerializer serializer(...);
}

# Keep Retrofit
-keepattributes Signature
-keepattributes Exceptions

# Keep data classes for serialization
-keep class com.gridline.app.data.remote.dto.** { *; }
-keep class com.gridline.app.domain.model.** { *; }
-keep class com.gridline.app.data.local.entity.** { *; }

# Keep widget receivers
-keep class com.gridline.app.widget.**Receiver { *; }
