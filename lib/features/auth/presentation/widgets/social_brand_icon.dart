import 'package:flutter/material.dart';

enum SocialBrand { facebook, google }

/// Monochrome brand silhouettes from Simple Icons (CC0), not font characters.
/// Source: https://github.com/simple-icons/simple-icons/tree/develop/icons
class SocialBrandIcon extends StatelessWidget {
  const SocialBrandIcon({super.key, required this.brand});
  final SocialBrand brand;
  @override
  Widget build(BuildContext context) => Semantics(
    label: brand == SocialBrand.facebook ? 'Facebook' : 'Google',
    image: true,
    child: SizedBox.square(
      dimension: 22,
      child: CustomPaint(painter: _BrandPainter(brand)),
    ),
  );
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter(this.brand);
  final SocialBrand brand;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      brand == SocialBrand.facebook ? _facebook : _google,
      Paint()..color = const Color(0xFF333333),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandPainter oldDelegate) => brand != oldDelegate.brand;
  static final _facebook = Path()
    ..moveTo(9.101, 23.691)
    ..lineTo(9.101, 15.711)
    ..lineTo(6.627, 15.711)
    ..lineTo(6.627, 12.044)
    ..lineTo(9.101, 12.044)
    ..lineTo(9.101, 10.464)
    ..cubicTo(9.101, 6.379, 10.949, 4.486, 14.959, 4.486)
    ..cubicTo(15.36, 4.486, 15.914, 4.528, 16.427, 4.589)
    ..arcToPoint(
      Offset(17.568, 4.784),
      radius: Radius.elliptical(8.68, 8.68),
      rotation: 0.0,
      largeArc: false,
      clockwise: true,
    )
    ..lineTo(17.568, 8.109)
    ..arcToPoint(
      Offset(16.915, 8.073),
      radius: Radius.elliptical(8.623, 8.623),
      rotation: 0.0,
      largeArc: false,
      clockwise: false,
    )
    ..arcToPoint(
      Offset(16.182, 8.064),
      radius: Radius.elliptical(26.805, 26.805),
      rotation: 0.0,
      largeArc: false,
      clockwise: false,
    )
    ..cubicTo(15.475, 8.064, 14.923, 8.16, 14.507, 8.373)
    ..arcToPoint(
      Offset(13.828, 8.995),
      radius: Radius.elliptical(1.686, 1.686),
      rotation: 0.0,
      largeArc: false,
      clockwise: false,
    )
    ..cubicTo(13.57, 9.415, 13.454, 9.99, 13.454, 10.747)
    ..lineTo(13.454, 12.044)
    ..lineTo(17.373, 12.044)
    ..lineTo(16.987, 14.147)
    ..lineTo(16.7, 15.711)
    ..lineTo(13.454, 15.711)
    ..lineTo(13.454, 23.956)
    ..cubicTo(19.396, 23.238, 24.0, 18.179, 24.0, 12.044)
    ..cubicTo(24.0, 5.417, 18.627, 0.044, 12.0, 0.044)
    ..cubicTo(5.373, 0.044, 0.0, 5.417, 0.0, 12.044)
    ..cubicTo(0.0, 17.672, 3.874, 22.394, 9.101, 23.691)
    ..close();
  static final _google = Path()
    ..moveTo(12.48, 10.92)
    ..lineTo(12.48, 14.2)
    ..lineTo(20.32, 14.2)
    ..cubicTo(20.08, 16.04, 19.467, 17.387, 18.533, 18.333)
    ..cubicTo(17.386, 19.48, 15.6, 20.733, 12.48, 20.733)
    ..cubicTo(7.653, 20.733, 3.88, 16.84, 3.88, 12.013)
    ..cubicTo(3.88, 7.186, 7.653, 3.293, 12.48, 3.293)
    ..cubicTo(15.08, 3.293, 16.987, 4.32, 18.387, 5.64)
    ..lineTo(20.694, 3.333)
    ..cubicTo(18.747, 1.44, 16.133, 0.0, 12.48, 0.0)
    ..cubicTo(5.867, 0.0, 0.307, 5.387, 0.307, 12.0)
    ..cubicTo(0.307, 18.613, 5.867, 24.0, 12.48, 24.0)
    ..cubicTo(16.053, 24.0, 18.747, 22.827, 20.853, 20.64)
    ..cubicTo(23.013, 18.48, 23.693, 15.427, 23.693, 12.973)
    ..cubicTo(23.693, 12.213, 23.64, 11.506, 23.52, 10.92)
    ..lineTo(12.48, 10.92)
    ..close();
}
