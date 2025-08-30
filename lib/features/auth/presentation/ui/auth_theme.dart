import 'package:flutter/material.dart';

/// Colors from Figma
class AuthColors {
  static const white = Colors.white;
  static const bg = Color(0xFF18171C);
  static const inputFill = Color(0xFF242327);
  static const hint = Color(0xFFF8F8F8);
  static const divider = Color(0xFFF8F8F8);
  static const brand = Color(0xFFB0CB1F);
  static const maybeBlack = Color(0xFF101010);
  static const textPrimary = Colors.white;
}

class AuthDims {
  static const hPad = 24.0;
  static const radius8 = 8.0;
  static const radius12 = 12.0;

  static const fieldH = 48.0;
  static const fieldHPad = 16.0;
  static const fieldVPad = 12.0;
  static const buttonH = 48.0;
}

/// Generic Decorator for TextField/TextFormField
InputDecoration authInputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: AuthColors.hint),
  filled: true,
  fillColor: AuthColors.inputFill,
  contentPadding: const EdgeInsets.symmetric(
      horizontal: AuthDims.fieldHPad, vertical: AuthDims.fieldVPad),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AuthDims.radius8),
    borderSide: BorderSide.none,
  ),
);

/// Primary button style (48 px)
ButtonStyle authPrimaryButtonStyle() => FilledButton.styleFrom(
  backgroundColor: AuthColors.brand,
  disabledBackgroundColor: AuthColors.brand.withValues(alpha: 0.4),
  foregroundColor: AuthColors.bg,
  minimumSize: const Size.fromHeight(AuthDims.buttonH),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AuthDims.radius12),
  ),
  textStyle: TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
  ),
);

/// Outlined Google button style (48 px)
ButtonStyle authGoogleButtonStyle() => OutlinedButton.styleFrom(
  backgroundColor: AuthColors.white,
  foregroundColor: AuthColors.bg,
  side: BorderSide.none,
  minimumSize: const Size.fromHeight(AuthDims.buttonH),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AuthDims.radius12),
  ),
  textStyle: const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
  ),
);