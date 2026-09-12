import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/metadata/visual_metadata_service.dart';
import '../../domain/models/wish.dart';
import '../../domain/games/game_id.dart';
import '../tokens/app_tokens.dart';

/// An atmospheric backdrop component that asynchronously renders character or weapon
/// Gacha Splash Art ([VisualAssetType.gachaIcon]) with smooth gradient edge blending.
class AppSplashBackdrop extends ConsumerStatefulWidget {
  final String? canonicalItemId;
  final String itemName;
  final String? secondaryCanonicalItemId;
  final String? secondaryItemName;
  final WishItemType itemType;
  final int rarity;
  final double? height;
  final Alignment imageAlignment;
  final Color? blendColor;
  final double imageOpacity;
  final Widget? child;
  final BorderRadius? borderRadius;
  final GameId gameId;

  const AppSplashBackdrop({
    super.key,
    this.canonicalItemId,
    required this.itemName,
    this.secondaryCanonicalItemId,
    this.secondaryItemName,
    this.itemType = WishItemType.character,
    this.rarity = 5,
    this.height,
    this.imageAlignment = Alignment.centerRight,
    this.blendColor,
    this.imageOpacity = 0.75,
    this.child,
    this.borderRadius,
    this.gameId = GameId.genshinImpact,
  });

  @override
  ConsumerState<AppSplashBackdrop> createState() => _AppSplashBackdropState();
}

class _AppSplashBackdropState extends ConsumerState<AppSplashBackdrop> {
  File? _imageFile;
  File? _secondaryImageFile;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    _loadSplash();
  }

  @override
  void didUpdateWidget(covariant AppSplashBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canonicalItemId != widget.canonicalItemId ||
        oldWidget.itemName != widget.itemName ||
        oldWidget.secondaryCanonicalItemId != widget.secondaryCanonicalItemId ||
        oldWidget.secondaryItemName != widget.secondaryItemName ||
        oldWidget.gameId != widget.gameId) {
      _imageFile = null;
      _secondaryImageFile = null;
      _loadSplash();
    }
  }

  Future<void> _loadSplash() async {
    final revision = ++_loadRevision;
    if (widget.gameId != GameId.genshinImpact) return;
    final service = ref.read(visualMetadataServiceProvider);

    try {
      final files = await Future.wait<File?>([
        service.resolveSplashFile(
          canonicalItemId: widget.canonicalItemId,
          fallbackName: widget.itemName,
          itemType: widget.itemType,
          rarity: widget.rarity,
        ),
        if (widget.secondaryItemName?.trim().isNotEmpty == true)
          service.resolveSplashFile(
            canonicalItemId: widget.secondaryCanonicalItemId,
            fallbackName: widget.secondaryItemName!.trim(),
            itemType: widget.itemType,
            rarity: widget.rarity,
          )
        else
          Future<File?>.value(),
      ]);

      if (mounted && revision == _loadRevision) {
        setState(() {
          _imageFile = files[0];
          _secondaryImageFile = files[1];
        });
      }
    } catch (_) {}
  }

  Widget _buildArtwork(File file, {required Key key, required bool isLeft}) {
    final image = Image.file(
      file,
      key: key,
      alignment: Alignment.center,
      fit: widget.itemType == WishItemType.weapon
          ? BoxFit.contain
          : BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );

    if (widget.itemType != WishItemType.weapon) return image;

    // Weapon gacha assets are tall transparent 1:2 canvases. Rotating their
    // layout before fitting keeps the complete silhouette visible in a wide
    // dashboard card instead of magnifying and cropping the central shaft.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Transform.rotate(
        angle: isLeft ? -0.08 : 0.08,
        child: RotatedBox(quarterTurns: isLeft ? 1 : 3, child: image),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blendColor = widget.blendColor ?? context.appColors.surface;
    final radius = widget.borderRadius ?? AppRadius.border12;
    final hasPrimary = _imageFile != null && _imageFile!.existsSync();
    final hasSecondary =
        _secondaryImageFile != null && _secondaryImageFile!.existsSync();
    final hasDualArtwork = hasPrimary && hasSecondary;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(color: blendColor, borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Background Splash Art (if resolved)
          if (hasPrimary && hasSecondary) ...[
            Positioned.fill(
              child: ClipPath(
                clipper: const _DiagonalHalfClipper(isLeft: true),
                child: Opacity(
                  opacity: widget.imageOpacity,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.62,
                      heightFactor: 1,
                      child: _buildArtwork(
                        _imageFile!,
                        key: const ValueKey('dual-splash-primary'),
                        isLeft: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: ClipPath(
                clipper: const _DiagonalHalfClipper(isLeft: false),
                child: Opacity(
                  opacity: widget.imageOpacity,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: 0.62,
                      heightFactor: 1,
                      child: _buildArtwork(
                        _secondaryImageFile!,
                        key: const ValueKey('dual-splash-secondary'),
                        isLeft: false,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                key: const ValueKey('dual-splash-diagonal-divider'),
                painter: _DiagonalDividerPainter(
                  color: context.appColors.goldAccent.withOpacity(0.22),
                ),
              ),
            ),
          ] else if (hasPrimary)
            Positioned.fill(
              child: Opacity(
                opacity: widget.imageOpacity,
                child: _buildArtwork(
                  _imageFile!,
                  key: const ValueKey('single-splash-primary'),
                  isLeft: widget.imageAlignment.x <= 0,
                ),
              ),
            )
          else if (hasSecondary)
            Positioned.fill(
              child: Opacity(
                opacity: widget.imageOpacity,
                child: _buildArtwork(
                  _secondaryImageFile!,
                  key: const ValueKey('single-splash-secondary'),
                  isLeft: widget.imageAlignment.x <= 0,
                ),
              ),
            ),

          // Gradient masks for seamless text readability
          if (hasPrimary || hasSecondary) ...[
            // Horizontal gradient (left fade)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      blendColor.withOpacity(
                        widget.itemType == WishItemType.weapon
                            ? 0.42
                            : (hasDualArtwork ? 0.72 : 0.95),
                      ),
                      blendColor.withOpacity(
                        widget.itemType == WishItemType.weapon
                            ? 0.28
                            : (hasDualArtwork ? 0.54 : 0.7),
                      ),
                      blendColor.withOpacity(
                        widget.itemType == WishItemType.weapon
                            ? 0.34
                            : (hasDualArtwork ? 0.56 : 0.2),
                      ),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            // Subtle vertical vignette
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      blendColor.withOpacity(0.3),
                      Colors.transparent,
                      blendColor.withOpacity(0.6),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // Foreground content
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _DiagonalHalfClipper extends CustomClipper<Path> {
  final bool isLeft;

  const _DiagonalHalfClipper({required this.isLeft});

  @override
  Path getClip(Size size) {
    final topSplit = size.width * 0.56;
    final bottomSplit = size.width * 0.44;
    return isLeft
        ? (Path()
            ..moveTo(0, 0)
            ..lineTo(topSplit, 0)
            ..lineTo(bottomSplit, size.height)
            ..lineTo(0, size.height)
            ..close())
        : (Path()
            ..moveTo(topSplit, 0)
            ..lineTo(size.width, 0)
            ..lineTo(size.width, size.height)
            ..lineTo(bottomSplit, size.height)
            ..close());
  }

  @override
  bool shouldReclip(covariant _DiagonalHalfClipper oldClipper) =>
      oldClipper.isLeft != isLeft;
}

class _DiagonalDividerPainter extends CustomPainter {
  final Color color;

  const _DiagonalDividerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.25;
    canvas.drawLine(
      Offset(size.width * 0.56, 0),
      Offset(size.width * 0.44, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _DiagonalDividerPainter oldDelegate) =>
      oldDelegate.color != color;
}
