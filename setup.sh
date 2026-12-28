#!/bin/sh
set -e
flutter create --org com.example --project-name astro_daily --platforms android,web .
flutter pub add material_ui firebase_core firebase_auth cloud_firestore firebase_messaging provider http shared_preferences url_launcher shimmer smooth_page_indicator video_player youtube_player_iframe
flutter pub add dev:flutter_native_splash dev:flutter_lints
dart run tool/patch_android.dart
dart run flutter_native_splash:create
rm -f test/widget_test.dart
