# Flutter wrapper and plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Isar native library & JNI bridge
-keep class dev.isar.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
-keep class org.dartlang.jni.** { *; }

# Flutter Play Store deferred components are not used in this app
-dontwarn com.google.android.play.core.**
