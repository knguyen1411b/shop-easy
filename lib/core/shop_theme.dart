import 'package:flutter/material.dart';

abstract final class ShopTheme {
  // === BẢNG MÀU CHỦ ĐẠO & CHỮ (sửa tại đây để đổi toàn app) ===
  static const primary = Color(0xFF3755D9); // Màu nhấn chính (nút, icon active)
  static const onPrimary = Colors.white; // Chữ/icon trên nền màu nhấn
  static const ink = Color(0xFF1B294B); // Chữ chính đậm
  static const muted = Color(0xFF5D6983); // Chữ phụ, icon mờ

  // === MÀU NỀN & BỀ MẶT ===
  static const background = Color(0xFFF3F5FC); // Nền toàn màn hình
  static const surface = Colors.white; // Nền thẻ (card), AppBar, ô nhập liệu
  static const softBlue = Color(
    0xFFEAEFFF,
  ); // Nền khối nổi bật nhẹ (banner, tóm tắt giỏ)
  static const navy = Color(
    0xFF202F60,
  ); // Nền tối thương hiệu (Auth, thẻ Doanh thu)
  static const imagePlaceholder = Color(0xFFF0F2F5); // Nền chờ tải ảnh

  // === MÀU TRẠNG THÁI ===
  static const success = Color(0xFF087859);
  static const warning = Color(0xFF986515);
  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFEECEB);

  // === VIỀN & BO GÓC ===
  static const border = Color(
    0xFFE6EAF5,
  ); // Màu viền chung (input, divider, button, card)
  static const radius = 20.0; // Bo góc thẻ lớn (card, surface)
  static const controlRadius = 12.0; // Bo góc nút, ô nhập liệu, chip
  static const surfaceBorderWidth =
      0.0; // Đổi > 0 (vd: 1.0) để bật viền cho mọi thẻ Card/Surface
  static const inputBorderWidth = 1.0; // Độ dày viền ô nhập liệu

  static const surfaceShadow = [
    BoxShadow(color: Color(0x061E305C), offset: Offset(0, 6), blurRadius: 24),
  ];

  /// Tạo decoration chuẩn cho card/khung — tiện bật/tắt nền, viền, bo góc tại 1 nơi.
  static BoxDecoration surfaceDecoration({
    Color color = surface,
    double radius = radius,
    Color borderColor = border,
    double borderWidth = surfaceBorderWidth,
    List<BoxShadow>? shadow = surfaceShadow,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: borderWidth > 0
        ? Border.all(color: borderColor, width: borderWidth)
        : null,
    boxShadow: shadow,
  );

  static OutlineInputBorder inputBorder(
    Color color, {
    double width = inputBorderWidth,
  }) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(controlRadius),
    borderSide: BorderSide(color: color, width: width),
  );

  static InputDecoration inputDecoration({
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
    labelText: labelText,
    labelStyle: const TextStyle(fontSize: 14, color: muted),
    hintText: hintText,
    prefixIcon: prefixIcon == null
        ? null
        : Icon(prefixIcon, size: 20, color: muted),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: inputBorder(border),
    enabledBorder: inputBorder(border),
    focusedBorder: inputBorder(primary, width: 1.5),
    errorBorder: inputBorder(danger),
    focusedErrorBorder: inputBorder(danger, width: 1.5),
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      surface: surface,
      onSurface: ink,
      outline: muted,
      outlineVariant: border,
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const text = TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.6, color: ink),
      bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: ink),
      bodySmall: TextStyle(fontSize: 12, height: 1.5, color: muted),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'BeVietnamPro',
      textTheme: text,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          shape: controlShape,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(44, 48),
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: controlShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 48),
          foregroundColor: ink,
          side: const BorderSide(color: border),
          shape: controlShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(border),
        enabledBorder: inputBorder(border),
        focusedBorder: inputBorder(primary, width: 1.5),
        errorBorder: inputBorder(danger),
        focusedErrorBorder: inputBorder(danger, width: 1.5),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: softBlue,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected) ? primary : muted,
          ),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: softBlue,
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: muted),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: softBlue,
        side: const BorderSide(color: border),
        shape: controlShape,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        labelStyle: const TextStyle(fontSize: 13, color: ink),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: surfaceBorderWidth > 0
              ? const BorderSide(color: border, width: surfaceBorderWidth)
              : BorderSide.none,
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onPrimary : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : border,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: muted,
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        titleTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        subtitleTextStyle: TextStyle(fontSize: 12, height: 1.5, color: muted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        shape: controlShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(4),
        thumbColor: WidgetStatePropertyAll(muted.withValues(alpha: 0.3)),
      ),
    );
  }
}
