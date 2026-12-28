import 'package:astro_daily/core/app_settings.dart';
import 'package:astro_daily/core/widgets.dart';
import 'package:astro_daily/features/apod/domain/apod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English is the default language', () {
    expect(AppSettings().locale.languageCode, 'en');
  });

  test('Apod.fromJson strips HTML and keeps the image url', () {
    final apod = Apod.fromJson({
      'date': '2026-12-20',
      'title': 'Nebula',
      'explanation': '<p>Explanation: A <a href="x">bright</a> cloud.</p>',
      'hdurl': 'https://example.com/a.jpg',
      'permalink': 'https://example.com/page',
      'media_type': 'image',
    });
    expect(apod.explanation, 'A bright cloud.');
    expect(apod.imageUrl, 'https://example.com/a.jpg');
    expect(apod.videoUrl, '');
    expect(Apod.fromJson(apod.toJson()).title, 'Nebula');
  });

  test('Apod.fromJson removes the "tomorrow" line and decodes entities', () {
    for (final word in ['picture:</strong>', 'image: </strong>']) {
      final apod = Apod.fromJson({
        'explanation':
            "<strong>Explanation:</strong> Dust &amp; gas&#8230;<br><strong>Tomorrow's $word rain",
      });
      expect(apod.explanation, 'Dust & gas…');
    }
  });

  test('YouTube videos are found and survive saving', () {
    final apod = Apod.fromJson({
      'media_type': 'video',
      'basic_html': '<iframe width="960" src="//www.youtube.com/embed/_3pqiS2mtrI?rel=0"></iframe>',
    });
    expect(apod.videoUrl, 'https://www.youtube.com/embed/_3pqiS2mtrI?rel=0');
    expect(Apod.fromJson(apod.toJson()).youtubeId, '_3pqiS2mtrI');
  });

  test('MP4 videos are found', () {
    final apod = Apod.fromJson({
      'media_type': 'video',
      'basic_html': '<video controls title=""><source src="https://example.com/v.mp4" type="video/mp4">',
    });
    expect(apod.videoUrl, 'https://example.com/v.mp4');
    expect(apod.youtubeId, isNull);
  });

  test('Only NASA pictures are resized', () {
    expect(
      resizedImageUrl('https://assets.science.nasa.gov/content/dam/science/cds/a.jpg', 640),
      'https://assets.science.nasa.gov/dynamicimage/assets/science/cds/a.jpg?w=640&h=640&fit=clip',
    );
    expect(resizedImageUrl('https://example.com/a.jpg', 640), 'https://example.com/a.jpg');
  });
}
