import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'creator_camera_result.dart';

enum CreatorCaptureMode { photo, video }

class CreatorFilter {
  final String name;
  final List<double> matrix;
  const CreatorFilter(this.name, this.matrix);
}

const _identity = <double>[
  1,0,0,0,0, 0,1,0,0,0, 0,0,1,0,0, 0,0,0,1,0,
];

class CreatorCameraPage extends StatefulWidget {
  final CreatorCaptureMode initialMode;
  final int maxVideoSeconds;
  final String title;

  const CreatorCameraPage({
    super.key,
    this.initialMode = CreatorCaptureMode.video,
    this.maxVideoSeconds = 60,
    this.title = 'Create',
  });

  @override
  State<CreatorCameraPage> createState() => _CreatorCameraPageState();
}

class _CreatorCameraPageState extends State<CreatorCameraPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  CreatorCaptureMode _mode = CreatorCaptureMode.video;
  bool _initializing = true;
  bool _recording = false;
  bool _flash = false;
  bool _grid = false;
  bool _beauty = false;
  int _elapsed = 0;
  int _countdown = 0;
  int _timerSeconds = 0;
  double _zoom = 1;
  double _baseZoom = 1;
  double _minZoom = 1;
  double _maxZoom = 1;
  double _speed = 1;
  Timer? _recordTimer;
  Timer? _countdownTimer;
  int _filterIndex = 0;
  bool _showFilters = false;
  bool _showTools = true;

  static const _filters = <CreatorFilter>[
    CreatorFilter('Original', _identity),
    CreatorFilter('Vivid', <double>[
      1.18,0,0,0,4, 0,1.12,0,0,2, 0,0,1.08,0,2, 0,0,0,1,0,
    ]),
    CreatorFilter('Warm', <double>[
      1.12,0,0,0,10, 0,1.04,0,0,3, 0,0,.90,0,-2, 0,0,0,1,0,
    ]),
    CreatorFilter('Cool', <double>[
      .94,0,0,0,-2, 0,1.02,0,0,2, 0,0,1.14,0,8, 0,0,0,1,0,
    ]),
    CreatorFilter('Cinema', <double>[
      1.05,0,0,0,3, 0,.98,0,0,1, 0,0,.82,0,-5, 0,0,0,1,0,
    ]),
    CreatorFilter('Mono', <double>[
      .33,.33,.33,0,0, .33,.33,.33,0,0, .33,.33,.33,0,0, 0,0,0,1,0,
    ]),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _mode = widget.initialMode;
    _initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recordTimer?.cancel();
    _countdownTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _controller?.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _initialize();
    }
  }

  Future<void> _initialize({CameraLensDirection lens = CameraLensDirection.back}) async {
    if (mounted) setState(() => _initializing = true);
    final permissions = await [Permission.camera, Permission.microphone].request();
    if (!(permissions[Permission.camera]?.isGranted ?? false) ||
        !(permissions[Permission.microphone]?.isGranted ?? false)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera and microphone permissions are required.')),
        );
        Navigator.pop(context);
      }
      return;
    }
    try {
      _cameras = await availableCameras();
      final selected = _cameras.firstWhere(
        (camera) => camera.lensDirection == lens,
        orElse: () => _cameras.first,
      );
      await _controller?.dispose();
      final controller = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      _minZoom = await controller.getMinZoomLevel();
      _maxZoom = await controller.getMaxZoomLevel();
      await controller.setFocusMode(FocusMode.auto);
      await controller.setExposureMode(ExposureMode.auto);
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _zoom = _minZoom;
        _initializing = false;
        _flash = false;
      });
    } catch (_) {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _flipCamera() async {
    if (_recording || _controller == null) return;
    final lens = _controller!.description.lensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    await _initialize(lens: lens);
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next = !_flash;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _flash = next);
    } catch (_) {}
  }

  Future<void> _capture() async {
    if (_countdown > 0 || _controller == null || !_controller!.value.isInitialized) return;
    if (_timerSeconds > 0) {
      setState(() => _countdown = _timerSeconds);
      _countdownTimer?.cancel();
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_countdown <= 1) {
          timer.cancel();
          setState(() => _countdown = 0);
          _performCapture();
        } else {
          setState(() => _countdown--);
        }
      });
      return;
    }
    await _performCapture();
  }

  Future<void> _performCapture() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      if (_mode == CreatorCaptureMode.photo) {
        final file = await controller.takePicture();
        if (mounted) Navigator.pop(context, CreatorCameraResult(
          path: file.path,
          isVideo: false,
          filterName: _filters[_filterIndex].name,
        ));
      } else if (_recording) {
        await _stopVideo();
      } else {
        await controller.startVideoRecording();
        setState(() {
          _recording = true;
          _elapsed = 0;
          _showTools = false;
        });
        _recordTimer?.cancel();
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) return;
          setState(() => _elapsed++);
          if (_elapsed >= widget.maxVideoSeconds) _stopVideo();
        });
      }
    } catch (_) {}
  }

  Future<void> _stopVideo() async {
    final controller = _controller;
    if (controller == null || !controller.value.isRecordingVideo) return;
    _recordTimer?.cancel();
    final file = await controller.stopVideoRecording();
    if (!mounted) return;
    setState(() {
      _recording = false;
      _showTools = true;
    });
    Navigator.pop(context, CreatorCameraResult(
      path: file.path,
      isVideo: true,
      filterName: _filters[_filterIndex].name,
    ));
  }

  void _onScaleStart(ScaleStartDetails details) => _baseZoom = _zoom;
  Future<void> _onScaleUpdate(ScaleUpdateDetails details) async {
    final controller = _controller;
    if (controller == null || details.pointerCount != 2) return;
    final next = (_baseZoom * details.scale).clamp(_minZoom, _maxZoom);
    await controller.setZoomLevel(next);
    if (mounted) setState(() => _zoom = next);
  }

  Future<void> _focus(TapDownDetails details, BoxConstraints constraints) async {
    final controller = _controller;
    if (controller == null) return;
    final point = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );
    try {
      await controller.setFocusPoint(point);
      await controller.setExposurePoint(point);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (!_initializing && controller != null && controller.value.isInitialized)
            LayoutBuilder(builder: (context, constraints) {
              return GestureDetector(
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onTapDown: (details) => _focus(details, constraints),
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.previewSize?.height ?? 1080,
                      height: controller.value.previewSize?.width ?? 1920,
                      child: ColorFiltered(
                        colorFilter: ColorFilter.matrix(_filters[_filterIndex].matrix),
                        child: CameraPreview(controller),
                      ),
                    ),
                  ),
                ),
              );
            })
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_beauty)
            IgnorePointer(child: Container(color: Colors.white.withValues(alpha: .035))),
          if (_grid) _buildGrid(),
          _buildTopBar(),
          if (_showTools) _buildRightTools(),
          _buildBottomControls(),
          if (_showFilters) _buildFilters(),
          if (_countdown > 0)
            Center(child: Text('$_countdown', style: const TextStyle(
              color: Colors.white, fontSize: 96, fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 20, color: Colors.black)],
            ))),
          if (_recording)
            Positioned(
              top: 58,
              left: 0,
              right: 0,
              child: Center(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                child: Text('${(_elapsed ~/ 60).toString().padLeft(2, '0')}:${(_elapsed % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              )),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() => Positioned(
    top: 0, left: 0, right: 0,
    child: SafeArea(child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        _circleButton(Icons.close, () => Navigator.pop(context)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(24)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.music_note, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text('Add sound', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ]),
        ),
        const Spacer(),
        SizedBox(width: 42, child: Center(child: Text('${_zoom.toStringAsFixed(1)}x', style: const TextStyle(color: Colors.white)))),
      ]),
    )),
  );

  Widget _buildRightTools() => Positioned(
    right: 10, top: 100,
    child: SafeArea(child: Column(children: [
      _tool(Icons.flip_camera_ios_outlined, 'Flip', _flipCamera),
      _tool(_flash ? Icons.flash_on : Icons.flash_off, 'Flash', _toggleFlash),
      _tool(Icons.auto_fix_high, 'Beauty', () => setState(() => _beauty = !_beauty), active: _beauty),
      _tool(Icons.filter_vintage_outlined, 'Filters', () => setState(() => _showFilters = !_showFilters), active: _showFilters),
      _tool(Icons.timer_outlined, _timerSeconds == 0 ? 'Timer' : '${_timerSeconds}s', () {
        setState(() => _timerSeconds = _timerSeconds == 0 ? 3 : _timerSeconds == 3 ? 10 : 0);
      }),
      _tool(Icons.grid_3x3, 'Grid', () => setState(() => _grid = !_grid), active: _grid),
      _tool(Icons.speed, '${_speed}x', () {
        const speeds = [.5, 1.0, 2.0, 3.0];
        final index = speeds.indexOf(_speed);
        setState(() => _speed = speeds[(index + 1) % speeds.length]);
      }),
    ])),
  );

  Widget _buildBottomControls() => Positioned(
    left: 0, right: 0, bottom: 18,
    child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (!_recording) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _modeButton('PHOTO', CreatorCaptureMode.photo),
        const SizedBox(width: 22),
        _modeButton('VIDEO', CreatorCaptureMode.video),
      ]),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        _circleButton(Icons.photo_library_outlined, () {}, size: 48),
        GestureDetector(
          onTap: _capture,
          onLongPressStart: (_) {
            if (_mode == CreatorCaptureMode.video && !_recording) _capture();
          },
          onLongPressEnd: (_) {
            if (_mode == CreatorCaptureMode.video && _recording) _stopVideo();
          },
          child: SizedBox(width: 90, height: 90, child: Stack(alignment: Alignment.center, children: [
            if (_recording) CircularProgressIndicator(
              value: _elapsed / widget.maxVideoSeconds,
              strokeWidth: 6,
              color: Colors.red,
              backgroundColor: Colors.white30,
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: _recording ? 42 : 68,
              height: _recording ? 42 : 68,
              decoration: BoxDecoration(
                color: _mode == CreatorCaptureMode.photo ? Colors.white : Colors.red,
                shape: _recording ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: _recording ? BorderRadius.circular(12) : null,
                border: Border.all(color: Colors.white, width: 4),
              ),
            ),
          ])),
        ),
        _circleButton(Icons.check, () { if (_recording) _stopVideo(); }, size: 48),
      ]),
      const SizedBox(height: 5),
      Text(_mode == CreatorCaptureMode.photo ? 'Tap for photo' : 'Tap or hold to record',
        style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ])),
  );

  Widget _buildFilters() => Positioned(
    left: 0, right: 0, bottom: 150,
    child: Container(
      height: 112,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(color: Colors.black54),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _filters.length,
        itemBuilder: (context, index) => GestureDetector(
          onTap: () => setState(() => _filterIndex = index),
          child: SizedBox(width: 78, child: Column(children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Colors.orange, Colors.purple, Colors.blue]),
                border: Border.all(color: index == _filterIndex ? Colors.white : Colors.transparent, width: 3),
              ),
              child: index == _filterIndex ? const Icon(Icons.check, color: Colors.white) : null,
            ),
            const SizedBox(height: 5),
            Text(_filters[index].name, style: const TextStyle(color: Colors.white, fontSize: 11)),
          ])),
        ),
      ),
    ),
  );

  Widget _buildGrid() => IgnorePointer(child: Column(children: [
    const Spacer(), const Divider(color: Colors.white38, height: 1), const Spacer(),
    const Divider(color: Colors.white38, height: 1), const Spacer(),
  ]));

  Widget _modeButton(String label, CreatorCaptureMode mode) => GestureDetector(
    onTap: () => setState(() => _mode = mode),
    child: Text(label, style: TextStyle(
      color: _mode == mode ? Colors.white : Colors.white54,
      fontWeight: _mode == mode ? FontWeight.w800 : FontWeight.w500,
      fontSize: 13,
    )),
  );

  Widget _tool(IconData icon, String label, VoidCallback onTap, {bool active = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: GestureDetector(onTap: onTap, child: Column(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: active ? Colors.white : Colors.black45, shape: BoxShape.circle),
        child: Icon(icon, color: active ? Colors.black : Colors.white, size: 21),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, shadows: [Shadow(blurRadius: 5, color: Colors.black)])),
    ])),
  );

  Widget _circleButton(IconData icon, VoidCallback onTap, {double size = 42}) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: size, height: size,
      decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: size * .48),
    ),
  );
}
