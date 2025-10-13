import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/save_service.dart';
import 'package:myapp/save_service_stub.dart'
    if (dart.library.html) 'package:myapp/save_service_web.dart'
    if (dart.library.io) 'package:myapp/save_service_mobile.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final List<CameraDescription> cameras = await availableCameras();
  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  const MyApp({required this.cameras, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Cámara Local',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: AutoCameraPage(cameras: cameras),
    );
  }
}

class AutoCameraPage extends StatefulWidget {
  final List<CameraDescription> cameras;
  const AutoCameraPage({required this.cameras, super.key});

  @override
  State<AutoCameraPage> createState() => _AutoCameraPageState();
}

class _AutoCameraPageState extends State<AutoCameraPage> {
  CameraController? _controller;
  bool _isInitialized = false;
  Timer? _timer;
  double _interval = 5;
  int _imageCount = 0;
  final List<XFile> _images = <XFile>[];
  bool _isCapturing = false;
  XFile? _selectedImage;
  late final SaveService _saveService;
  String? _directoryPath;

  @override
  void initState() {
    super.initState();
    _saveService = getSaveService();
    _initPermissionsAndCamera();
  }

  Future<void> _initPermissionsAndCamera() async {
    if (await Permission.camera.request().isGranted) {
      if (widget.cameras.isNotEmpty) {
        for (CameraDescription cameraDescription in widget.cameras) {
          try {
            _controller = CameraController(
              cameraDescription,
              ResolutionPreset.high,
              enableAudio: false,
            );
            await _controller!.initialize();
            setState(() => _isInitialized = true);
            break;
          } on CameraException catch (e) {
            _showErrorSnackBar(
                'Error al inicializar la cámara: ${cameraDescription.name} - $e');
          }
        }
        if (!_isInitialized) {
          _showErrorSnackBar('No se pudo inicializar ninguna cámara.');
        }
      } else {
        _showErrorSnackBar('No se encontraron cámaras disponibles.');
      }
    } else {
      _showErrorSnackBar('Se requieren permisos de cámara.');
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void _toggleCapturing() {
    if (_isCapturing) {
      _stopCapturing();
    } else {
        if (_directoryPath == null && !kIsWeb) {
          _showErrorSnackBar('Por favor, selecciona una carpeta de destino antes de iniciar la captura.');
          return;
        }
      _startCapturing();
    }
  }

  void _startCapturing() {
    setState(() => _isCapturing = true);
    if (!kIsWeb) {
      WakelockPlus.enable();
    }
    _timer = Timer.periodic(Duration(seconds: _interval.toInt()), (Timer timer) {
      if (!_isCapturing) {
        timer.cancel();
      } else {
        _takePicture();
      }
    });
    _takePicture();
  }

  void _stopCapturing() {
    setState(() => _isCapturing = false);
    if (!kIsWeb) {
      WakelockPlus.disable();
    }
    _timer?.cancel();
  }

  Future<void> _takePicture() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _controller!.value.isTakingPicture) {
      return;
    }

    try {
      final XFile file = await _controller!.takePicture();
      setState(() {
        _imageCount++;
        _images.insert(0, file);
      });
      await _saveImage(file);
    } on CameraException catch (e) {
      _showErrorSnackBar('Error al tomar la foto: $e');
    }
  }

  Future<void> _saveImage(XFile imageFile) async {
    if (_directoryPath == null && !kIsWeb) {
      final Directory directory = await Directory.systemTemp.createTemp('camera_app');
      _directoryPath = directory.path;
    }
    await _saveService.save(imageFile, _directoryPath);
  }

  Future<void> _selectDirectory() async {
    if (kIsWeb) {
      setState(() {
        _directoryPath = 'web_download';
      });
      _showErrorSnackBar('En la web, las imágenes se descargarán como un ZIP.');
      return;
    }
    final String? directoryPath = await FilePicker.platform.getDirectoryPath();
    if (directoryPath != null) {
      setState(() {
        _directoryPath = directoryPath;
      });
      _showErrorSnackBar('Carpeta seleccionada: $directoryPath');
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _timer?.cancel();
    if (!kIsWeb) {
      WakelockPlus.disable();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Cámara Local'),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          _buildCameraPreview(),
          _buildControls(),
          _buildGallery(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        tooltip: 'Seleccionar Imagen',
        child: const Icon(Icons.photo_library),
      ),
    );
  }

  Widget _buildImageWidget(XFile imageFile) {
    if (kIsWeb) {
      return Image.network(
        imageFile.path,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error,
                StackTrace? stackTrace) =>
            const Icon(Icons.error, color: Colors.red),
      );
    } else {
      return Image.file(
        File(imageFile.path),
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error,
                StackTrace? stackTrace) =>
            const Icon(Icons.error, color: Colors.red),
      );
    }
  }

  Widget _buildCameraPreview() {
     return Expanded(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (_selectedImage != null)
            Center(child: _buildImageWidget(_selectedImage!))
          else if (_isInitialized && _controller != null)
            AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: CameraPreview(_controller!),
            )
          else
            const Center(child: CircularProgressIndicator()),
          if (_selectedImage != null)
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => setState(() => _selectedImage = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey[200],
      child: Column(
        children: <Widget>[
          Text('Fotos tomadas: $_imageCount',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (_directoryPath != null && !kIsWeb)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Guardando en: $_directoryPath',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Text('Intervalo:'),
              Expanded(
                child: Slider(
                  value: _interval,
                  min: 1,
                  max: 60,
                  divisions: 59,
                  label: '${_interval.toInt()} s',
                  onChanged: _isCapturing
                      ? null
                      : (double value) => setState(() => _interval = value),
                ),
              ),
              Text('${_interval.toInt()} s'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: _selectDirectory,
                icon: const Icon(Icons.folder_open),
                label: const Text('Seleccionar Carpeta'),
              ),
              ElevatedButton.icon(
                onPressed: !_isInitialized
                    ? null
                    : _toggleCapturing,
                icon: Icon(_isCapturing ? Icons.stop : Icons.camera_alt),
                label: Text(_isCapturing ? 'Detener' : 'Iniciar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isCapturing ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGallery() {
    return Expanded(
      child: Container(
        color: Colors.black,
        child: _images.isEmpty
            ? const Center(
                child: Text('Aún no se han tomado fotos',
                    style: TextStyle(color: Colors.white)))
            : GridView.builder(
                padding: const EdgeInsets.all(4.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4.0,
                  mainAxisSpacing: 4.0,
                ),
                itemCount: _images.length,
                itemBuilder: (BuildContext context, int index) {
                   return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedImage = _images[index];
                      });
                    },
                    child: _buildImageWidget(_images[index]),
                  );
                },
              ),
      ),
    );
  }
}
