import 'dart:io';

/// Adds INTERNET permission and the https query needed to open links.
void main() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    stderr.writeln('Manifest not found. Run "flutter create ." first.');
    exit(1);
  }
  var xml = file.readAsStringSync();
  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirst('<application',
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
  }
  if (!xml.contains('android:scheme="https"')) {
    const intent = '<intent><action android:name="android.intent.action.VIEW"/>'
        '<data android:scheme="https"/></intent>';
    xml = xml.contains('<queries>')
        ? xml.replaceFirst('<queries>', '<queries>\n        $intent')
        : xml.replaceFirst('</manifest>', '    <queries>$intent</queries>\n</manifest>');
  }
  file.writeAsStringSync(xml.replaceFirst('android:label="astro_daily"', 'android:label="AstroDaily"'));
  stdout.writeln('AndroidManifest updated.');
}
