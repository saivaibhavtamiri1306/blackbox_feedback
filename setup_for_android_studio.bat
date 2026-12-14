@echo off
setlocal enabledelayedexpansion
echo ============================================================
echo   BLACKBOX // QA OS - One-Click Android Studio Setup
echo ============================================================
echo.

where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Flutter is not in your PATH. Please install Flutter first.
    pause
    exit /b 1
)

echo [1/5] Generating native Android/iOS scaffolding for your Flutter SDK...
call flutter create --org com.saivaibhav --project-name blackbox_feedback --platforms=android,ios .
if %errorlevel% neq 0 (
    echo [ERROR] flutter create failed.
    pause
    exit /b 1
)

if exist "test\widget_test.dart" (
    del /f /q "test\widget_test.dart"
    echo       Removed default counter widget_test.dart
)

echo.
echo [2/5] Configuring MainActivity.kt for Biometric Auth (FlutterFragmentActivity)...
set "MAIN_KT=android\app\src\main\kotlin\com\saivaibhav\blackbox_feedback\MainActivity.kt"
if exist "%MAIN_KT%" (
    (
        echo package com.saivaibhav.blackbox_feedback
        echo.
        echo import io.flutter.embedding.android.FlutterFragmentActivity
        echo.
        echo class MainActivity : FlutterFragmentActivity^(^)
    ) > "%MAIN_KT%"
    echo       Patched %MAIN_KT%
) else (
    echo [WARN] MainActivity.kt not found at expected path. Please update it to extend FlutterFragmentActivity manually.
)

echo.
echo [3/5] Patching AndroidManifest.xml permissions and app label...
powershell -NoProfile -Command ^
  "$p = 'android\app\src\main\AndroidManifest.xml';" ^
  "if (Test-Path $p) {" ^
  "  $c = Get-Content $p -Raw;" ^
  "  if ($c -notmatch 'USE_BIOMETRIC') {" ^
  "    $perms = \"    <uses-permission android:name=`\"android.permission.INTERNET`\"/>`r`n    <uses-permission android:name=`\"android.permission.USE_BIOMETRIC`\"/>`r`n    <uses-permission android:name=`\"android.permission.CAMERA`\"/>`r`n\";" ^
  "    $c = $c -replace '(<application)', ($perms + '$1');" ^
  "  }" ^
  "  $c = $c -replace 'android:label=\"[^\"]+\"', 'android:label=\"BLACKBOX\"';" ^
  "  Set-Content $p $c -NoNewline;" ^
  "  Write-Host '      Patched AndroidManifest.xml';" ^
  "}"

echo.
echo [4/5] Patching Android minSdk = 23 and compileSdk/targetSdk = 36...
powershell -NoProfile -Command ^
  "$kts = 'android\app\build.gradle.kts';" ^
  "$gvy = 'android\app\build.gradle';" ^
  "if (Test-Path $kts) {" ^
  "  $c = Get-Content $kts -Raw;" ^
  "  $c = $c -replace 'compileSdk\s*=\s*[^\r\n]+', 'compileSdk = 36';" ^
  "  $c = $c -replace 'minSdk\s*=\s*[^\r\n]+', 'minSdk = 23';" ^
  "  $c = $c -replace 'targetSdk\s*=\s*[^\r\n]+', 'targetSdk = 36';" ^
  "  Set-Content $kts $c -NoNewline;" ^
  "  Write-Host '      Patched build.gradle.kts';" ^
  "} elseif (Test-Path $gvy) {" ^
  "  $c = Get-Content $gvy -Raw;" ^
  "  $c = $c -replace 'compileSdk\s*=?\s*[^\r\n]+', 'compileSdk = 36';" ^
  "  $c = $c -replace 'minSdk\s*=?\s*[^\r\n]+', 'minSdk = 23';" ^
  "  $c = $c -replace 'targetSdk\s*=?\s*[^\r\n]+', 'targetSdk = 36';" ^
  "  Set-Content $gvy $c -NoNewline;" ^
  "  Write-Host '      Patched build.gradle';" ^
  "}"

echo.
echo [5/5] Installing packages, running static analysis, and unit tests...
call flutter pub get
if %errorlevel% neq 0 (
    echo [ERROR] flutter pub get failed.
    pause
    exit /b 1
)

call flutter analyze
call flutter test

echo.
echo ============================================================
echo   DONE! Next steps:
echo   1. Copy your Firebase google-services.json into:
echo      android\app\google-services.json
echo   2. Open this folder in Android Studio (File -> Open).
echo ============================================================
pause
