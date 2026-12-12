# ML Kit: el plugin de reconocimiento de texto referencia los modelos de
# chino, devanagari, japonés y coreano, que no se incluyen (solo se usa el
# alfabeto latino). Sin estas reglas, R8 falla por clases ausentes.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
