import 'package:flutter_test/flutter_test.dart';
import 'package:hawiisaac/core/utils/helpers/video_url_helper.dart';

void main() {
  const h = 'https://api.hykxapp.com/vital-media';

  test('uses videos.1080 when present (480 missing)', () {
    expect(
      VideoUrlHelper.from1080({
        'video': 'http://api.hykxapp.com/vital-media/1080/0231.mp4',
        'videos': {'480': null, '1080': 'http://api.hykxapp.com/vital-media/1080/0231.mp4', '4k': 'http://api.hykxapp.com/vital-media/4k/0231.mp4'},
      }),
      '$h/1080/0231.mp4',
    );
  });

  test('ignores 480 default in video and picks videos.1080', () {
    expect(
      VideoUrlHelper.from1080({
        'video': 'http://api.hykxapp.com/vital-media/480/0214.mp4',
        'videos': {'480': 'http://api.hykxapp.com/vital-media/480/0214.mp4', '1080': 'http://api.hykxapp.com/vital-media/1080/0214.mp4', '4k': null},
      }),
      '$h/1080/0214.mp4',
    );
  });

  test('maps 480/4k video url to 1080 when videos map is absent', () {
    expect(VideoUrlHelper.from1080({'video': 'http://api.hykxapp.com/vital-media/480/0032.mp4'}), '$h/1080/0032.mp4');
    expect(VideoUrlHelper.from1080({'video': 'https://api.hykxapp.com/vital-media/4k/0032.mp4'}), '$h/1080/0032.mp4');
  });

  test('keeps dataset gif and detects it', () {
    final u = VideoUrlHelper.from1080({
      'video': 'http://api.hykxapp.com/dataset-media/videos/0858-Qoujh3Q.gif',
      'videos': {'480': null, '1080': null, '4k': null},
    });
    expect(u, 'https://api.hykxapp.com/dataset-media/videos/0858-Qoujh3Q.gif');
    expect(VideoUrlHelper.isGif(u), isTrue);
    expect(VideoUrlHelper.isGif('$h/1080/1.mp4'), isFalse);
  });

  test('empty / null', () {
    expect(VideoUrlHelper.from1080({'video': null}), '');
    expect(VideoUrlHelper.from1080({'video': 'null'}), '');
  });
}
