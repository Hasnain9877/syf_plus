import '/pages/reelsplayer.dart';
import '/utils/color.dart';
import 'package:flutter/material.dart';

class FullScreenImage extends StatefulWidget {
  final String imageUrl, type;

  const FullScreenImage({
    super.key,
    required this.imageUrl,
    required this.type,
  });

  @override
  State<FullScreenImage> createState() => _FullScreenImageState();
}

class _FullScreenImageState extends State<FullScreenImage> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Tap anywhere to go back
      },
      child: Scaffold(
        backgroundColor: appbgcolor,
        appBar: AppBar(
          backgroundColor: appbgcolor,
          surfaceTintColor: transparent,
          leading: /* Back button */ InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            highlightColor: transparent,
            onTap: () {
              Navigator.pop(context);
            },
            child: const Icon(Icons.arrow_back, size: 20, color: white),
          ),
        ),
        body: SafeArea(
          child: widget.type == "video"
              ? ReelsPlayer(
                  contentId: "0",
                  index: 0,
                  videoUrl: widget.imageUrl,
                  thumbnailImg: "",
                )
              : Center(
                  child: Hero(
                    tag: widget.imageUrl,
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 3,
                      child: Image.network(
                        widget.imageUrl,
                        height: MediaQuery.sizeOf(context).height,
                        width: MediaQuery.sizeOf(context).width,
                        fit: BoxFit.fill,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.broken_image,
                            color: white,
                            size: 50,
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
