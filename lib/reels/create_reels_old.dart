// import 'package:deepar_flutter_plus/deepar_flutter_plus.dart';
// import '/pages/gallery_image_video.dart';
// import '/reels/music_bottomsheet_open.dart';
// import '/reels/music_bottomsheet_open_provider.dart';
// import '/utils/color.dart';
// import '/utils/constant.dart';
// import '/utils/dimens.dart';
// import '/utils/utils.dart';
// import '/reels/circle_icon_button_ui.dart';
// import '/reels/createreelsprovider.dart';
// import '/widget/mynetworkimg.dart';
// import '/widget/mytext.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';

// class CreateReels extends StatefulWidget {
//   const CreateReels({super.key});

//   @override
//   State<CreateReels> createState() => _CreateReelsState();
// }

// class _CreateReelsState extends State<CreateReels> with WidgetsBindingObserver {
//   late CreateReelsProvider createReelsProvider;
//   late MusicBottomsheetOpenProvider musicBottomsheetOpenProvider;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     createReelsProvider = Provider.of<CreateReelsProvider>(
//       context,
//       listen: false,
//     );
//     musicBottomsheetOpenProvider = Provider.of<MusicBottomsheetOpenProvider>(
//       context,
//       listen: false,
//     );
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       createReelsProvider.onGetPermission(context);
//     });
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     createReelsProvider.onDisposeEffect();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.paused) {
//       createReelsProvider.onDisposeEffect();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: transparent,
//         statusBarIconBrightness: Brightness.light,
//       ),
//     );
//     return Consumer2<CreateReelsProvider, MusicBottomsheetOpenProvider>(
//       builder:
//           (context, createReelsProvider, musicBottomsheetOpenProvider, child) {
//             return PopScope(
//               onPopInvokedWithResult: (didPop, result) {
//                 createReelsProvider.resetReelState();
//                 createReelsProvider.onDisposeEffect();
//                 musicBottomsheetOpenProvider.clearSelectedMusic();
//               },
//               child: Scaffold(backgroundColor: appbgcolor, body: _buildView()),
//             );
//           },
//     );
//   }

//   Widget _buildView() {
//     final isInit = createReelsProvider.isInitializeEffect;

//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         if (isInit)
//           Transform.scale(
//             scale:
//                 (MediaQuery.sizeOf(context).width /
//                     MediaQuery.sizeOf(context).height) *
//                 4,
//             child: DeepArPreviewPlus(createReelsProvider.deepArController),
//           )
//         else
//           Container(
//             color: Colors.black,
//             child: const Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.videocam_off, color: Colors.white54, size: 48),
//                   SizedBox(height: 12),
//                   Text(
//                     'Camera initializing...',
//                     style: TextStyle(color: Colors.white54, fontSize: 14),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//         /* Music Selected data show */
//         if (musicBottomsheetOpenProvider.hasSelectedMusic)
//           Positioned(
//             top: 20,
//             child: SafeArea(
//               child: Stack(
//                 clipBehavior: Clip.none,
//                 children: [
//                   Container(
//                     height: 60,
//                     width: 200,
//                     padding: EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: black.withValues(alpha: 0.2),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: .center,
//                       spacing: 6,
//                       children: [
//                         MyNetworkImage(
//                           imagePath:
//                               musicBottomsheetOpenProvider.selectMusicImage,
//                           height: 40,
//                           width: 40,
//                           radius: 10,
//                           fit: BoxFit.cover,
//                         ),
//                         Expanded(
//                           child: MyText(
//                             text:
//                                 musicBottomsheetOpenProvider.selectMusicTitle ??
//                                 "",
//                             color: white,
//                             maxline: 2,
//                             fontsizeNormal: Dimens.textMedium,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Positioned(
//                     top: -8,
//                     right: -8,
//                     child: InkWell(
//                       splashColor: transparent,
//                       focusColor: transparent,
//                       hoverColor: transparent,
//                       highlightColor: transparent,
//                       onTap: () {
//                         printLog("fasd fhksfkasdf dfclick");
//                         musicBottomsheetOpenProvider.clearSelectedMusic();
//                       },
//                       child: Icon(Icons.close, size: 25, color: white),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         Positioned(
//           top: 65,
//           child: Container(
//             width: MediaQuery.sizeOf(context).width,
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               crossAxisAlignment: .end,
//               children: [
//                 CircleIconButtonUi(
//                   circleSize: 40,
//                   iconSize: 20,
//                   color: blackFeed,
//                   icon: "ic_close.webp",
//                   iconColor: white,
//                   callback: () {
//                     if (!context.mounted) return;
//                     if (Navigator.canPop(context)) {
//                       Navigator.pop(context);
//                     }
//                     createReelsProvider.resetReelState();
//                   },
//                 ),
//                 const SizedBox(height: 20),
//                 CircleIconButtonUi(
//                   circleSize: 40,
//                   iconSize: 20,
//                   color: blackFeed,
//                   icon: createReelsProvider.isFlashOn
//                       ? "ic_flash_on.webp"
//                       : "ic_flash_off.webp",
//                   iconColor: white,
//                   callback: createReelsProvider.onSwitchEffectFlash,
//                 ),
//                 const SizedBox(height: 20),
//                 CircleIconButtonUi(
//                   circleSize: 40,
//                   iconSize: 20,
//                   color: blackFeed,
//                   icon: "ic_rotate_camera.webp",
//                   iconColor: white,
//                   callback: () {
//                     createReelsProvider.onSwitchEffectCamera(context);
//                   },
//                 ),
//                 const SizedBox(height: 20),
//                 GestureDetector(
//                   onTap: () {
//                     musicBottomsheetOpenProvider.setTrimDuration(
//                       createReelsProvider.selectedDuration,
//                     );
//                     showModalBottomSheet(
//                       context: context,
//                       isDismissible: true,
//                       isScrollControlled: true,
//                       enableDrag: true,
//                       sheetAnimationStyle: AnimationStyle(
//                         curve: Curves.bounceInOut,
//                         duration: Duration(milliseconds: 600),
//                       ),
//                       builder: (context) {
//                         return MusicBottomsheetOpen();
//                       },
//                     );
//                     // fetchFeed(0);
//                   },
//                   child: Container(
//                     height: 40,
//                     width: 40,
//                     padding: const EdgeInsets.only(right: 2),
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: blackFeed,
//                     ),
//                     child: Center(
//                       child: Icon(Icons.music_note, size: 20, color: white),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 CircleIconButtonUi(
//                   circleSize: 40,
//                   iconSize: 20,
//                   color: blackFeed,
//                   icon: "ic_effect.webp",
//                   iconColor: white,
//                   callback: () {
//                     createReelsProvider.onToggleEffect();
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ),
//         Positioned(bottom: 185, child: buildEffectUI()),
//         Positioned(
//           bottom: 125,
//           child: Visibility(
//             visible: createReelsProvider.isRecording == "stop",
//             child: Container(
//               height: 43,
//               width: MediaQuery.sizeOf(context).width,
//               color: transparent,
//               child: Center(
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   padding: const EdgeInsets.only(left: 15),
//                   child: ListView.builder(
//                     shrinkWrap: true,
//                     scrollDirection: Axis.horizontal,
//                     itemCount: createReelsProvider.recordingDurations.length,
//                     padding: const EdgeInsets.symmetric(vertical: 6),
//                     itemBuilder: (context, index) => Padding(
//                       padding: const EdgeInsets.only(right: 10),
//                       child: GestureDetector(
//                         onTap: () => createReelsProvider
//                             .onChangeRecordingDuration(index),
//                         child: Container(
//                           height: 20,
//                           width: 50,
//                           decoration: BoxDecoration(
//                             color:
//                                 createReelsProvider.selectedDuration ==
//                                     createReelsProvider
//                                         .recordingDurations[index]
//                                 ? colorPrimary
//                                 : white.withValues(alpha: .6),
//                             borderRadius: BorderRadius.circular(100),
//                           ),
//                           child: Center(
//                             child: MyText(
//                               text:
//                                   "${createReelsProvider.recordingDurations[index]}s",
//                               color:
//                                   createReelsProvider.selectedDuration ==
//                                       createReelsProvider
//                                           .recordingDurations[index]
//                                   ? white
//                                   : blackFeed,
//                               fontsizeNormal: 14,
//                               fontwaight: FontWeight.w500,
//                               maxline: 1,
//                               multilanguage: false,
//                               overflow: TextOverflow.ellipsis,
//                               textalign: TextAlign.center,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: 20,
//           child: Container(
//             width: MediaQuery.sizeOf(context).width,
//             color: transparent,
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Row(
//               children: [
//                 const Expanded(child: Offstage()),
//                 GestureDetector(
//                   onTap: () async {
//                     Utils.navigatePage(
//                       context,
//                       GalleryImageVideo(uploadType: "reel"),
//                       "2",
//                     );
//                   },
//                   child: Container(
//                     height: 40,
//                     width: 40,
//                     alignment: Alignment.center,
//                     decoration: const BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: blackFeed,
//                     ),
//                     child: const Icon(
//                       Icons.photo_rounded,
//                       size: 20,
//                       color: white,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 40),
//                 Expanded(
//                   child: GestureDetector(
//                     onLongPressStart: (details) {
//                       createReelsProvider.onLongPressStart(
//                         context,
//                         details,
//                         musicBottomsheetOpenProvider.trimMusicPath,
//                         musicBottomsheetOpenProvider.selectMusicId,
//                       );
//                     },
//                     onTap: () {
//                       printLog(
//                         "My Trim path ${musicBottomsheetOpenProvider.selectMusicId}",
//                       );
//                     },
//                     onLongPressEnd: (details) {
//                       printLog(
//                         "My Trim path ${musicBottomsheetOpenProvider.trimMusicPath}",
//                       );
//                       printLog(
//                         "My Trim path ${musicBottomsheetOpenProvider.selectMusicId}",
//                       );

//                       createReelsProvider.onLongPressEnd(
//                         context,
//                         musicBottomsheetOpenProvider.trimMusicPath,
//                         musicBottomsheetOpenProvider.selectMusicId,
//                       );
//                     },
//                     child: Container(
//                       height: 100,
//                       width: 100,
//                       color: transparent,
//                       child: Center(
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             SizedBox(
//                               height: 55,
//                               width: 55,
//                               child: CircularProgressIndicator(
//                                 value: createReelsProvider.isRecording == "stop"
//                                     ? 1
//                                     : createReelsProvider.countTime *
//                                           (1 /
//                                               createReelsProvider
//                                                   .selectedDuration),
//                                 backgroundColor: Colors.white.withValues(
//                                   alpha: 51,
//                                 ),
//                                 color: createReelsProvider.isRecording == "stop"
//                                     ? white
//                                     : colorAccent,
//                                 strokeWidth: 8,
//                                 strokeCap: StrokeCap.round,
//                               ),
//                             ),
//                             Container(
//                               height: 45,
//                               width: 45,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color:
//                                     (createReelsProvider.isRecording == "stop")
//                                     ? blackFeed
//                                     : colorPrimary,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 40, height: 40),
//                 const SizedBox(width: 40),
//                 const Expanded(child: Offstage()),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   /* New Effect Widget */
//   Widget buildEffectUI() {
//     return Visibility(
//       visible: createReelsProvider.isShowEffects,
//       child: Container(
//         height: 100,
//         width: MediaQuery.sizeOf(context).width,
//         color: transparent,
//         child: Center(
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.only(left: 15),
//             child: ListView.builder(
//               shrinkWrap: true,
//               scrollDirection: Axis.horizontal,
//               itemCount: createReelsProvider.effectsCollection.length,
//               padding: const EdgeInsets.symmetric(vertical: 0),
//               itemBuilder: (context, index) => Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: (index == 0)
//                     ? GestureDetector(
//                         onTap: () => createReelsProvider.onClearEffect(index),
//                         child: SizedBox(
//                           width: 90,
//                           child: Column(
//                             mainAxisAlignment: .center,
//                             crossAxisAlignment: .center,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(1.2),
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: transparent,
//                                   border: Border.all(
//                                     color:
//                                         createReelsProvider
//                                                 .selectedEffectIndex ==
//                                             index
//                                         ? colorAccent
//                                         : Theme.of(
//                                             context,
//                                           ).colorScheme.inversePrimary,
//                                     width: 1,
//                                   ),
//                                 ),
//                                 child: Container(
//                                   height: 60,
//                                   alignment: Alignment.center,
//                                   clipBehavior: Clip.antiAlias,
//                                   decoration: const BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: black,
//                                   ),
//                                   child: Image.asset(
//                                     "${Constant.videoImagePath}ic_none.webp",
//                                     color: Theme.of(
//                                       context,
//                                     ).colorScheme.inversePrimary,
//                                     width: 30,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               SizedBox(
//                                 width: 90,
//                                 child: Text(
//                                   "None",
//                                   maxLines: 1,
//                                   textAlign: TextAlign.center,
//                                   overflow: TextOverflow.clip,
//                                   style: TextStyle(
//                                     color:
//                                         createReelsProvider
//                                                 .selectedEffectIndex ==
//                                             index
//                                         ? colorPrimary
//                                         : Theme.of(
//                                             context,
//                                           ).colorScheme.inversePrimary,
//                                     fontSize: 12.5,
//                                     fontWeight: FontWeight.w400,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       )
//                     : GestureDetector(
//                         onTap: () => createReelsProvider.onChangeEffect(index),
//                         child: SizedBox(
//                           width: 90,
//                           child: Column(
//                             mainAxisAlignment: .center,
//                             crossAxisAlignment: .center,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(2),
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: transparent,
//                                   border: Border.all(
//                                     color:
//                                         createReelsProvider
//                                                 .selectedEffectIndex ==
//                                             index
//                                         ? colorPrimary
//                                         : Theme.of(
//                                             context,
//                                           ).colorScheme.inversePrimary,
//                                     width: 1,
//                                   ),
//                                 ),
//                                 child: Container(
//                                   height: 60,
//                                   alignment: Alignment.center,
//                                   clipBehavior: Clip.antiAlias,
//                                   decoration: const BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: transparent,
//                                   ),
//                                   child: Image.asset(
//                                     createReelsProvider.effectImages[index],
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               SizedBox(
//                                 width: 90,
//                                 child: MyText(
//                                   text: createReelsProvider.effectNames[index],
//                                   color:
//                                       createReelsProvider.selectedEffectIndex ==
//                                           index
//                                       ? colorPrimary
//                                       : Theme.of(
//                                           context,
//                                         ).colorScheme.inversePrimary,
//                                   fontsizeNormal: 12,
//                                   fontwaight: FontWeight.w400,
//                                   maxline: 1,
//                                   multilanguage: false,
//                                   overflow: TextOverflow.clip,
//                                   textalign: TextAlign.center,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
