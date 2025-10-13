import 'package:cross_file/cross_file.dart';
import 'package:myapp/save_service.dart';
import 'package:path/path.dart' as path;

class SaveServiceMobile implements SaveService {
  @override
  Future<void> save(XFile image, String? directoryPath) async {
    if (directoryPath != null) {
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String newPath = path.join(directoryPath, fileName);
      await image.saveTo(newPath);
    }
  }
}

SaveService getSaveService() => SaveServiceMobile();
