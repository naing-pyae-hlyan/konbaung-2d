# Keep essential Flutter classes and plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep annotations and attributes
-keepattributes *Annotation*

# Keep classes referenced via reflection (adjust as necessary)
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}

# Retain Parcelable implementation if used
-keepclassmembers class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}

# Add project-specific keep rules here if any libraries are removed at runtime by R8
# For example: -keep class com.example.myplugin.** { *; }