import 'dart:js_interop';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:myapp/save_service.dart';
import 'package:web/web.dart' as web;

class SaveServiceWeb implements SaveService {
  @override
  Future<void> save(XFile image, String? directoryPath) async {
    final Uint8List imageBytes = await image.readAsBytes();
    final web.Blob blob = web.Blob(<JSUint8Array>[imageBytes.toJS].toJS);
    final String url = web.URL.createObjectURL(blob);
    final web.HTMLAnchorElement anchor =
        web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    anchor.click();
    web.URL.revokeObjectURL(url);
  }
}

SaveService getSaveService() => SaveServiceWeb();
