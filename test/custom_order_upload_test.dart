import 'package:delibox/features/custom_order/models/upload_url_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('custom order upload response reads key and upload url', () {
    final response = UploadUrlResponse.fromJson({
      'success': true,
      'message': 'تم إنشاء رابط رفع مؤقت.',
      'data': {
        'key': 'custom-orders/4/5771682c-1e63-4195-92dd-13b57c622083.png',
        'upload_url':
            'http://enable-overtly-dorsal.ngrok-free.dev/api/v1/client/custom-orders/uploads/5771682c-1e63-4195-92dd-13b57c622083?expires=1797797868&extension=png&mimeType=image%2Fpng&userId=4&signature=d94566322ee21cd6cfdaa91c89315cc112f1082a96c1c46554945213911eb6fc',
        'headers': {'Content-Type': 'image/png'},
        'expires_at': '2026-12-20T20:17:48.718997Z',
      },
    });

    expect(response.success, isTrue);
    expect(response.key, 'custom-orders/4/5771682c-1e63-4195-92dd-13b57c622083.png');
    expect(response.uploadUrl, contains('/custom-orders/uploads/'));
    expect(response.contentType, 'image/png');
    expect(response.expiresAt, '2026-12-20T20:17:48.718997Z');
  });
}
