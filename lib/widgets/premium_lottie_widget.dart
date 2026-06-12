import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class PremiumLottieWidget extends StatefulWidget {
  final String lottieUrl;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit fit;

  const PremiumLottieWidget({
    Key? key,
    required this.lottieUrl,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  }) : super(key: key);

  @override
  State<PremiumLottieWidget> createState() => _PremiumLottieWidgetState();
}

class _PremiumLottieWidgetState extends State<PremiumLottieWidget> {
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: widget.fallback,
      );
    }

    return Lottie.network(
      widget.lottieUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) {
        // Fail-safe: Switch to local high-fidelity vector fallback on download/parse error
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _hasError = true;
            });
          }
        });
        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: widget.fallback,
        );
      },
      frameBuilder: (context, child, composition) {
        if (composition == null) {
          // Seamless loading: Show canvas drawings as placeholder while Lottie fetches
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: widget.fallback,
          );
        }
        return child;
      },
    );
  }
}
