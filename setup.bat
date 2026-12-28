@echo off
call flutter create --org com.example --project-name astro_daily --platforms android,web . || exit /b 1
call flutter pub add material_ui firebase_core firebase_auth cloud_firestore firebase_messaging provider http shared_preferences url_launcher shimmer smooth_page_indicator video_player youtube_player_iframe || exit /b 1
call flutter pub add dev:flutter_native_splash dev:flutter_lints || exit /b 1
call dart run tool/patch_android.dart || exit /b 1
call dart run flutter_native_splash:create || exit /b 1
if exist test\widget_test.dart del test\widget_test.dart
