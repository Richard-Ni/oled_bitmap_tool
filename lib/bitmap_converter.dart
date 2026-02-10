/// 取模方式枚举
enum ScanMode {
  rowByRow, // 逐行
  columnByColumn, // 逐列
  rowColumn, // 行列
  columnRow, // 列行
}

/// 像素格式枚举
enum PixelFormat {
  monochrome, // 单色（黑白）1位
  rgb565, // RGB565 16位
  rgb666, // RGB666 18位（3字节）
  rgb888, // RGB888 24位（3字节）
}

/// 取模选项
class ConversionOptions {
  final ScanMode scanMode;
  final PixelFormat pixelFormat; // 像素格式
  final bool isPositive; // true=阴码(亮点为1), false=阳码(亮点为0)（仅对单色有效）
  final bool isLsbFirst; // true=纵向(低位在前), false=倒向(高位在前)
  final bool isHex; // true=16进制, false=10进制
  final int bytesPerLine; // 每行输出字节数

  ConversionOptions({
    this.scanMode = ScanMode.rowByRow,
    this.pixelFormat = PixelFormat.monochrome,
    this.isPositive = true,
    this.isLsbFirst = true,
    this.isHex = true,
    this.bytesPerLine = 16,
  });

  ConversionOptions copyWith({
    ScanMode? scanMode,
    PixelFormat? pixelFormat,
    bool? isPositive,
    bool? isLsbFirst,
    bool? isHex,
    int? bytesPerLine,
  }) {
    return ConversionOptions(
      scanMode: scanMode ?? this.scanMode,
      pixelFormat: pixelFormat ?? this.pixelFormat,
      isPositive: isPositive ?? this.isPositive,
      isLsbFirst: isLsbFirst ?? this.isLsbFirst,
      isHex: isHex ?? this.isHex,
      bytesPerLine: bytesPerLine ?? this.bytesPerLine,
    );
  }
}

/// 点阵转换器
class BitmapConverter {
  /// 将点阵数据转换为字节数组（单色模式）
  static List<int> convertToBytes(
    List<List<bool>> bitmap,
    ConversionOptions options,
  ) {
    if (bitmap.isEmpty || bitmap[0].isEmpty) {
      return [];
    }

    final height = bitmap.length;
    final width = bitmap[0].length;

    switch (options.scanMode) {
      case ScanMode.rowByRow:
        return _convertRowByRow(bitmap, width, height, options);
      case ScanMode.columnByColumn:
        return _convertColumnByColumn(bitmap, width, height, options);
      case ScanMode.rowColumn:
        return _convertRowColumn(bitmap, width, height, options);
      case ScanMode.columnRow:
        return _convertColumnRow(bitmap, width, height, options);
    }
  }

  /// 将彩色图像数据转换为字节数组
  static List<int> convertColorToBytes(
    List<List<int>> colorBitmap, // 每个像素是颜色值 (ARGB)
    int width,
    int height,
    ConversionOptions options,
  ) {
    if (colorBitmap.isEmpty || colorBitmap[0].isEmpty) {
      return [];
    }

    List<int> bytes = [];

    // 根据像素格式转换
    switch (options.pixelFormat) {
      case PixelFormat.monochrome:
        // 不应该在这里处理单色，请使用 convertToBytes
        return [];

      case PixelFormat.rgb565:
        bytes = _convertToRGB565(colorBitmap, width, height, options);
        break;

      case PixelFormat.rgb666:
        bytes = _convertToRGB666(colorBitmap, width, height, options);
        break;

      case PixelFormat.rgb888:
        bytes = _convertToRGB888(colorBitmap, width, height, options);
        break;
    }

    return bytes;
  }

  /// 转换为 RGB565 格式（16位，5-6-5）
  static List<int> _convertToRGB565(
    List<List<int>> colorBitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    for (int row = 0; row < height; row++) {
      for (int col = 0; col < width; col++) {
        final color = colorBitmap[row][col];

        // 提取 RGB 分量（从 ARGB）
        final r = (color >> 16) & 0xFF;
        final g = (color >> 8) & 0xFF;
        final b = color & 0xFF;

        // 转换为 5-6-5 格式
        final r5 = (r >> 3) & 0x1F; // 5位红色
        final g6 = (g >> 2) & 0x3F; // 6位绿色
        final b5 = (b >> 3) & 0x1F; // 5位蓝色

        // 组合为16位值
        final rgb565 = (r5 << 11) | (g6 << 5) | b5;

        // 分割为2个字节（高字节在前）
        bytes.add((rgb565 >> 8) & 0xFF); // 高字节
        bytes.add(rgb565 & 0xFF); // 低字节
      }
    }

    return bytes;
  }

  /// 转换为 RGB666 格式（18位，存储为3字节，每字节6位有效）
  static List<int> _convertToRGB666(
    List<List<int>> colorBitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    for (int row = 0; row < height; row++) {
      for (int col = 0; col < width; col++) {
        final color = colorBitmap[row][col];

        // 提取 RGB 分量
        final r = (color >> 16) & 0xFF;
        final g = (color >> 8) & 0xFF;
        final b = color & 0xFF;

        // 转换为 6位格式（取高6位）
        final r6 = (r >> 2) & 0x3F; // 6位红色
        final g6 = (g >> 2) & 0x3F; // 6位绿色
        final b6 = (b >> 2) & 0x3F; // 6位蓝色

        // 存储为3个字节
        bytes.add(r6);
        bytes.add(g6);
        bytes.add(b6);
      }
    }

    return bytes;
  }

  /// 转换为 RGB888 格式（24位，3字节真彩色）
  static List<int> _convertToRGB888(
    List<List<int>> colorBitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    for (int row = 0; row < height; row++) {
      for (int col = 0; col < width; col++) {
        final color = colorBitmap[row][col];

        // 提取 RGB 分量
        final r = (color >> 16) & 0xFF;
        final g = (color >> 8) & 0xFF;
        final b = color & 0xFF;

        // 直接存储3个字节
        bytes.add(r);
        bytes.add(g);
        bytes.add(b);
      }
    }

    return bytes;
  }

  /// 逐行取模：横向逐行取点
  /// 从左到右，从上到下，每8行作为一个字节
  static List<int> _convertRowByRow(
    List<List<bool>> bitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    // 按8行为一组进行处理
    for (int row = 0; row < height; row += 8) {
      for (int col = 0; col < width; col++) {
        int byte = 0;
        for (int bit = 0; bit < 8 && row + bit < height; bit++) {
          if (bitmap[row + bit][col]) {
            if (options.isLsbFirst) {
              byte |= (1 << bit); // 低位在前
            } else {
              byte |= (1 << (7 - bit)); // 高位在前
            }
          }
        }
        if (!options.isPositive) {
          byte = (~byte) & 0xFF; // 阳码：取反
        }
        bytes.add(byte);
      }
    }

    return bytes;
  }

  /// 逐列取模：纵向逐列取点
  /// 从上到下，从左到右，每8列作为一个字节
  static List<int> _convertColumnByColumn(
    List<List<bool>> bitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    // 按8列为一组进行处理
    for (int col = 0; col < width; col += 8) {
      for (int row = 0; row < height; row++) {
        int byte = 0;
        for (int bit = 0; bit < 8 && col + bit < width; bit++) {
          if (bitmap[row][col + bit]) {
            if (options.isLsbFirst) {
              byte |= (1 << bit);
            } else {
              byte |= (1 << (7 - bit));
            }
          }
        }
        if (!options.isPositive) {
          byte = (~byte) & 0xFF;
        }
        bytes.add(byte);
      }
    }

    return bytes;
  }

  /// 行列取模：先横向取第一行的8个点，然后纵向取第二行的8个点
  /// 横向优先，纵向分组
  static List<int> _convertRowColumn(
    List<List<bool>> bitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    // 按8列为一组，每组内逐行处理
    for (int col = 0; col < width; col += 8) {
      for (int row = 0; row < height; row++) {
        int byte = 0;
        for (int bit = 0; bit < 8 && col + bit < width; bit++) {
          if (bitmap[row][col + bit]) {
            if (options.isLsbFirst) {
              byte |= (1 << bit);
            } else {
              byte |= (1 << (7 - bit));
            }
          }
        }
        if (!options.isPositive) {
          byte = (~byte) & 0xFF;
        }
        bytes.add(byte);
      }
    }

    return bytes;
  }

  /// 列行取模：先纵向取第一列的前8个点，然后横向取第二列的前8个点
  /// 纵向优先，横向分组
  static List<int> _convertColumnRow(
    List<List<bool>> bitmap,
    int width,
    int height,
    ConversionOptions options,
  ) {
    List<int> bytes = [];

    // 按8行为一组，每组内逐列处理
    for (int row = 0; row < height; row += 8) {
      for (int col = 0; col < width; col++) {
        int byte = 0;
        for (int bit = 0; bit < 8 && row + bit < height; bit++) {
          if (bitmap[row + bit][col]) {
            if (options.isLsbFirst) {
              byte |= (1 << bit);
            } else {
              byte |= (1 << (7 - bit));
            }
          }
        }
        if (!options.isPositive) {
          byte = (~byte) & 0xFF;
        }
        bytes.add(byte);
      }
    }

    return bytes;
  }

  /// 生成 C 语言数组代码
  static String generateCCode(
    List<int> bytes,
    ConversionOptions options, {
    String arrayName = 'bitmap',
    int width = 0,
    int height = 0,
  }) {
    StringBuffer sb = StringBuffer();

    // 添加注释
    sb.writeln('// 点阵大小: ${width}x${height}');
    sb.writeln('// 像素格式: ${_getPixelFormatName(options.pixelFormat)}');
    sb.writeln('// 取模方式: ${_getScanModeName(options.scanMode)}');

    if (options.pixelFormat == PixelFormat.monochrome) {
      sb.writeln(
          '// 取模选项: ${options.isPositive ? "阴码" : "阳码"}, ${options.isLsbFirst ? "纵向" : "倒向"}, ${options.isHex ? "16进制" : "10进制"}');
    } else {
      sb.writeln('// 输出格式: ${options.isHex ? "16进制" : "10进制"}');
    }

    sb.writeln('// 字节总数: ${bytes.length}');
    sb.writeln();

    // 数组声明
    sb.write('const unsigned char $arrayName[${bytes.length}] = {');

    // 输出数据
    for (int i = 0; i < bytes.length; i++) {
      if (i % options.bytesPerLine == 0) {
        sb.writeln();
        sb.write('    ');
      }

      if (options.isHex) {
        sb.write(
            '0x${bytes[i].toRadixString(16).padLeft(2, '0').toUpperCase()}');
      } else {
        sb.write('${bytes[i].toString().padLeft(3, ' ')}');
      }

      if (i < bytes.length - 1) {
        sb.write(', ');
      }
    }

    sb.writeln();
    sb.writeln('};');

    return sb.toString();
  }

  /// 获取像素格式名称
  static String _getPixelFormatName(PixelFormat format) {
    switch (format) {
      case PixelFormat.monochrome:
        return '单色（1位）';
      case PixelFormat.rgb565:
        return 'RGB565（16位）';
      case PixelFormat.rgb666:
        return 'RGB666（18位）';
      case PixelFormat.rgb888:
        return 'RGB888（24位）';
    }
  }

  /// 获取取模方式名称
  static String _getScanModeName(ScanMode mode) {
    switch (mode) {
      case ScanMode.rowByRow:
        return '逐行';
      case ScanMode.columnByColumn:
        return '逐列';
      case ScanMode.rowColumn:
        return '行列';
      case ScanMode.columnRow:
        return '列行';
    }
  }
}
