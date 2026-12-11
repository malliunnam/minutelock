import 'package:material_ui/material_ui.dart';

import '../models/minutelock_models.dart';
import '../widgets/app_badge.dart';

/// Tactile app icon tile with Pixel/iOS spring press feedback.
class TactileAppTile extends StatefulWidget {
  const TactileAppTile({
    super.key,
    required this.app,
    required this.onTap,
    this.onLongPress,
    this.isLocked = false,
    this.isSimulating = false,
    this.remainingSeconds = 0,
    this.iconSize = 52,
    this.showLabel = true,
    this.iconShape = LauncherIconShape.squircle,
  });

  final InstalledApp app;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isLocked;
  final bool isSimulating;
  final int remainingSeconds;
  final double iconSize;
  final bool showLabel;
  final LauncherIconShape iconShape;

  @override
  State<TactileAppTile> createState() => _TactileAppTileState();
}

class _TactileAppTileState extends State<TactileAppTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tile = AnimatedScale(
      scale: _pressed ? 0.90 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppBadge(
            appName: widget.app.name,
            packageName: widget.app.packageNameAndroid,
            iconBytes: widget.app.iconBytes,
            isLocked: widget.isLocked,
            remainingSeconds: widget.remainingSeconds,
            size: widget.iconSize,
            iconShape: widget.iconShape,
          ),
          if (widget.showLabel) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isSimulating)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                Flexible(
                  child: Text(
                    widget.app.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: widget.isLocked
                          ? Colors.white.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.94),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      shadows: const [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    return Tooltip(
      message: widget.app.name,
      waitDuration: const Duration(milliseconds: 800),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                setState(() => _pressed = false);
                widget.onLongPress?.call();
              },
        child: tile,
      ),
    );
  }
}
