import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Request camera & microphone permissions
  await Permission.camera.request();
  await Permission.microphone.request();

  // Get available cameras
  final cameras = await availableCameras();

  runApp(PhoneCamApp(cameras: cameras));
}

class PhoneCamApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  const PhoneCamApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhoneCam',
      theme: ThemeData.dark(),
      home: CameraStreamPage(cameras: cameras),
    );
  }
}

class CameraStreamPage extends StatefulWidget {
  final List<CameraDescription> cameras;
  const CameraStreamPage({super.key, required this.cameras});

  @override
  State<CameraStreamPage> createState() => _CameraStreamPageState();
}

class _CameraStreamPageState extends State<CameraStreamPage> {
  CameraController? _cameraController;
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  MediaStream? _localStream;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _initWebRTC();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _localRenderer.dispose();
    _localStream?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    if (widget.cameras.isEmpty) return;
    _cameraController = CameraController(
      widget.cameras[0],
      ResolutionPreset.medium,
      enableAudio: true,
    );
    await _cameraController?.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _initWebRTC() async {
    await _localRenderer.initialize();

    final mediaConstraints = {
      'audio': true,
      'video': {'facingMode': 'user'}
    };

    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    _localRenderer.srcObject = _localStream;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PhoneCam — Camera Stream')),
      body: Center(
        child: _localRenderer.srcObject != null
            ? RTCVideoView(_localRenderer, mirror: true)
            : _cameraController?.value.isInitialized == true
                ? CameraPreview(_cameraController!)
                : const CircularProgressIndicator(),
      ),
    );
  }
}
