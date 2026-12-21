# ONNX Runtime (looked up by name from native code)
-keep class ai.onnxruntime.** { *; }
-keepclassmembers class ai.onnxruntime.** { *; }
-dontwarn ai.onnxruntime.**

# Other plugins you use that also touch native code
-keep class org.tensorflow.lite.** { *; }
-dontwarn org.tensorflow.lite.**
-keep class com.ultralytics.** { *; }
-dontwarn com.ultralytics.**


-keep class ai.onnxruntime.TensorInfo { *; }
-keep class ai.onnxruntime.OnnxTensor { *; }
-keep class ai.onnxruntime.OnnxValue { *; }
-keep class ai.onnxruntime.OrtSession$** { *; }