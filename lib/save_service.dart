import 'package:cross_file/cross_file.dart';

abstract class SaveService {
  Future<void> save(XFile image, String? directoryPath);
}
