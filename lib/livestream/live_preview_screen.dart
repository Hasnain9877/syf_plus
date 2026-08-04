import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '/livestream/multiuserlive.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';

class LivePreviewScreen extends StatefulWidget {
  final bool isHost;
  final String userId;
  final String? isFake;
  final String? userImage;
  final String? userName;
  final String? name;
  final String? roomId;

  const LivePreviewScreen({
    super.key,
    required this.isHost,
    required this.userId,
    this.isFake,
    this.userImage,
    this.userName,
    this.name,
    this.roomId,
  });

  @override
  State<LivePreviewScreen> createState() => _LivePreviewScreenState();
}

class _LivePreviewScreenState extends State<LivePreviewScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  bool _isReady = false;
  bool _isFrontCamera = true;
  bool _isMicOn = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) return;

      final camera = _cameras.firstWhere(
        (cam) =>
            cam.lensDirection ==
            (_isFrontCamera
                ? CameraLensDirection.front
                : CameraLensDirection.back),
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: true,
      );

      await _controller!.initialize();

      if (!mounted) return;

      setState(() {
        _isReady = true;
      });
    } catch (e) {
      debugPrint("Camera init error: $e");
    }
  }

  Future<void> _switchCamera() async {
    _isFrontCamera = !_isFrontCamera;
    await _controller?.dispose();
    _controller = null;
    _isReady = false;
    if (!mounted) return;
    setState(() {});
    await _initCamera();
  }

  void _toggleMic() {
    _isMicOn = !_isMicOn;
    if (!mounted) return;
    setState(() {});
  }

  bool _startingLive = false;

  Future<void> _startLive() async {
    if (_startingLive) return;
    _startingLive = true;
    if (mounted) setState(() {});

    final fullName = (widget.name == null || widget.name!.isEmpty)
        ? (widget.userName ?? '')
        : widget.name!;

    // The camera plugin and Agora cannot reliably own the same camera at the
    // same time on every Android device. Release the preview first, then let
    // Agora initialize the camera on the live screen.
    final camera = _controller;
    _controller = null;
    _isReady = false;
    try {
      await camera?.dispose();
    } catch (e) {
      debugPrint('Camera release before live failed: $e');
    }

    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      Utils.pageRoute(
        MultiUserLive(
          isFake: widget.isFake ?? "",
          isHost: widget.isHost,
          userID: widget.userId,
          roomID: widget.roomId ?? '',
          userImage: widget.userImage ?? '',
          userName: fullName,
        ),
        250,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// Camera Preview
          if (_isReady && _controller != null)
            CameraPreview(_controller!)
          else
            const Center(child: CircularProgressIndicator()),

          /// Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    MyNetworkImage(
                      imagePath: widget.userImage ?? '',
                      height: 36,
                      width: 36,
                      radius: 36,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MyText(
                        text: widget.userName ?? '',
                        color: Colors.white,
                        fontsizeNormal: Dimens.textTitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// Controls
          Positioned(
            right: 16,
            bottom: 140,
            child: Column(
              children: [
                _controlButton(
                  icon: _isMicOn ? Icons.mic : Icons.mic_off,
                  label: _isMicOn ? 'Mic On' : 'Mic Off',
                  onTap: _toggleMic,
                ),
                const SizedBox(height: 16),
                _controlButton(
                  icon: Icons.flip_camera_ios,
                  label: 'Flip',
                  onTap: _switchCamera,
                ),
              ],
            ),
          ),

          /// Go Live Button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: GestureDetector(
              onTap: _startingLive ? null : _startLive,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: colorPrimary,
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: _startingLive
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Go Live",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
