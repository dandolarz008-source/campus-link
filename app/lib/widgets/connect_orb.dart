import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'node_logo.dart';

/// Connect button. It only shows the disconnected state: connecting and
/// connected visuals must be driven by a real handshake (Stage 7).
class ConnectOrb extends StatefulWidget {
  const ConnectOrb({super.key, required this.size, required this.onPressed});
  final double size;
  final VoidCallback onPressed;
  @override
  State<ConnectOrb> createState() => _ConnectOrbState();
}

class _ConnectOrbState extends State<ConnectOrb> {
  bool _down = false, _hover = false;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      button: true,
      child: AnimatedScale(
        scale: _down ? .95 : (_hover ? 1.03 : 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : ClMotion.fast,
        curve: ClMotion.curve,
        child: Material(
          color: ClColors.navy,
          shape: const CircleBorder(
            side: BorderSide(color: ClColors.line, width: 3),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            onHighlightChanged: (v) => setState(() => _down = v),
            onHover: (v) => setState(() => _hover = v),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widget.size,
                minHeight: widget.size,
              ),
              child: Padding(
                padding: const EdgeInsets.all(ClSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const NodeLogo(size: 40),
                    const SizedBox(height: ClSpace.sm),
                    Text(
                      'Not connected',
                      style: ClType.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Tap to connect',
                      style: ClType.caption.copyWith(color: ClColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
