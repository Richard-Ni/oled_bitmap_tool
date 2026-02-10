import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../bitmap_model.dart';
import '../bitmap_converter.dart';
import '../drawing_tools.dart';

/// 增强的点阵编辑器组件
class BitmapEditorEnhanced extends StatefulWidget {
  const BitmapEditorEnhanced({super.key});

  @override
  State<BitmapEditorEnhanced> createState() => _BitmapEditorEnhancedState();
}

class _BitmapEditorEnhancedState extends State<BitmapEditorEnhanced> {
  DrawingTool _currentTool = DrawingTool.pen;
  bool _isDrawing = false;
  bool _drawValue = true; // true=画黑点, false=擦除
  int _brushSize = 1; // 画笔大小（1-5）
  Color _currentColor = Colors.black; // RGB 模式下的当前颜色
  Color _backgroundColor = Colors.white; // RGB 模式下的背景色

  // 用于形状工具的起始点
  int? _startX;
  int? _startY;

  // 预览点（用于显示正在绘制的形状）
  List<Point> _previewPoints = [];

  // CustomPaint 的 GlobalKey，用于准确获取坐标
  final GlobalKey _paintKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Consumer<BitmapModel>(
      builder: (context, model, child) {
        return Column(
          children: [
            // 工具栏
            _buildToolbar(model),
            const SizedBox(height: 8),
            // 编辑区域
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  color: Colors.white,
                ),
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 10.0,
                  boundaryMargin: const EdgeInsets.all(100),
                  child: Center(
                    child: GestureDetector(
                      onPanStart: (details) {
                        _handlePanStart(details, model);
                      },
                      onPanUpdate: (details) {
                        _handlePanUpdate(details, model);
                      },
                      onPanEnd: (details) {
                        _handlePanEnd(model);
                      },
                      child: CustomPaint(
                        key: _paintKey,
                        size: Size(
                          model.width * 8.0,
                          model.height * 8.0,
                        ),
                        painter: BitmapPainter(
                          pixels: model.pixels,
                          colorPixels: model.colorPixels,
                          pixelFormat: model.pixelFormat,
                          backgroundColor: _backgroundColor,
                          width: model.width,
                          height: model.height,
                          previewPoints: _previewPoints,
                          previewValue: _drawValue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // 状态栏
            _buildStatusBar(model),
          ],
        );
      },
    );
  }

  /// 构建工具栏
  Widget _buildToolbar(BitmapModel model) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        border: Border(bottom: BorderSide(color: Colors.grey[400]!)),
      ),
      child: Column(
        children: [
          // 绘图工具
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildToolButton(
                DrawingTool.pen,
                Icons.edit,
                '画笔',
              ),
              _buildToolButton(
                DrawingTool.eraser,
                Icons.cleaning_services,
                '橡皮擦',
              ),
              _buildToolButton(
                DrawingTool.line,
                Icons.show_chart,
                '直线',
              ),
              _buildToolButton(
                DrawingTool.rectangle,
                Icons.crop_square,
                '矩形',
              ),
              _buildToolButton(
                DrawingTool.filledRectangle,
                Icons.rectangle,
                '实心矩形',
              ),
              _buildToolButton(
                DrawingTool.circle,
                Icons.circle_outlined,
                '圆形',
              ),
              _buildToolButton(
                DrawingTool.filledCircle,
                Icons.circle,
                '实心圆形',
              ),
              _buildToolButton(
                DrawingTool.fill,
                Icons.format_color_fill,
                '填充',
              ),
            ],
          ),

          // 画笔大小调节（仅在画笔或橡皮擦模式下显示）
          if (_currentTool == DrawingTool.pen ||
              _currentTool == DrawingTool.eraser) ...[
            const Divider(height: 16),
            Row(
              children: [
                const Text('画笔大小: '),
                Expanded(
                  child: Slider(
                    value: _brushSize.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: '$_brushSize',
                    onChanged: (value) {
                      setState(() {
                        _brushSize = value.round();
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$_brushSize',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],

          // 颜色选择器（仅在 RGB 模式且使用画笔工具时显示）
          if (model.pixelFormat != PixelFormat.monochrome &&
              _currentTool == DrawingTool.pen) ...[
            const Divider(height: 16),
            Row(
              children: [
                const Text('绘制颜色: '),
                const SizedBox(width: 8),
                // 当前颜色显示
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _currentColor,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                // 常用颜色快捷选择
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _buildColorButton(Colors.black),
                      _buildColorButton(Colors.white),
                      _buildColorButton(Colors.red),
                      _buildColorButton(Colors.green),
                      _buildColorButton(Colors.blue),
                      _buildColorButton(Colors.yellow),
                      _buildColorButton(Colors.cyan),
                      _buildColorButton(Colors.pink),
                      _buildColorButton(Colors.orange),
                      _buildColorButton(Colors.purple),
                      _buildColorButton(Colors.brown),
                      _buildColorButton(Colors.grey),
                      // 自定义颜色按钮
                      InkWell(
                        onTap: () => _showColorPicker(model),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.colorize, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          // 背景色选择器（仅在 RGB 模式下显示）
          if (model.pixelFormat != PixelFormat.monochrome) ...[
            const Divider(height: 16),
            Row(
              children: [
                const Text('背景颜色: '),
                const SizedBox(width: 8),
                // 当前背景色显示
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                // 常用背景色快捷选择
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _buildBackgroundColorButton(Colors.white),
                      _buildBackgroundColorButton(Colors.black),
                      _buildBackgroundColorButton(Colors.grey[300]!),
                      _buildBackgroundColorButton(Colors.grey[700]!),
                      _buildBackgroundColorButton(Colors.red[100]!),
                      _buildBackgroundColorButton(Colors.green[100]!),
                      _buildBackgroundColorButton(Colors.blue[100]!),
                      _buildBackgroundColorButton(Colors.yellow[100]!),
                      // 自定义背景色按钮
                      InkWell(
                        onTap: () => _showBackgroundColorPicker(model),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.palette, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          const Divider(height: 16),
          // 编辑操作
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => model.clear(),
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('清空'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => model.invert(),
                icon: const Icon(Icons.invert_colors, size: 18),
                label: const Text('反转'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => model.flipHorizontal(),
                icon: const Icon(Icons.flip, size: 18),
                label: const Text('水平翻转'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => model.flipVertical(),
                icon: const Icon(Icons.flip, size: 18),
                label: const Text('垂直翻转'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => model.rotateClockwise(),
                icon: const Icon(Icons.rotate_right, size: 18),
                label: const Text('顺时针'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => model.rotateCounterClockwise(),
                icon: const Icon(Icons.rotate_left, size: 18),
                label: const Text('逆时针'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建工具按钮
  Widget _buildToolButton(DrawingTool tool, IconData icon, String label) {
    final isSelected = _currentTool == tool;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _currentTool = tool;
            // 橡皮擦自动设置为擦除模式
            if (tool == DrawingTool.eraser) {
              _drawValue = false;
            } else {
              _drawValue = true;
            }
          });
        }
      },
      selectedColor: Colors.blue[200],
      backgroundColor: Colors.grey[300],
    );
  }

  /// 构建颜色按钮
  Widget _buildColorButton(Color color) {
    final isSelected = _currentColor == color;
    return InkWell(
      onTap: () {
        setState(() {
          _currentColor = color;
        });
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey,
            width: isSelected ? 3 : 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  /// 构建背景色按钮
  Widget _buildBackgroundColorButton(Color color) {
    final isSelected = _backgroundColor == color;
    return InkWell(
      onTap: () {
        setState(() {
          _backgroundColor = color;
        });
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey,
            width: isSelected ? 3 : 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  /// 显示颜色选择器对话框
  void _showColorPicker(BitmapModel model) {
    Color tempColor = _currentColor;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择颜色'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // RGB 滑块
              _buildColorSlider(
                'R',
                tempColor.red.toDouble(),
                Colors.red,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    value.round(),
                    tempColor.green,
                    tempColor.blue,
                  );
                },
              ),
              _buildColorSlider(
                'G',
                tempColor.green.toDouble(),
                Colors.green,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    tempColor.red,
                    value.round(),
                    tempColor.blue,
                  );
                },
              ),
              _buildColorSlider(
                'B',
                tempColor.blue.toDouble(),
                Colors.blue,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    tempColor.red,
                    tempColor.green,
                    value.round(),
                  );
                },
              ),
              const SizedBox(height: 16),
              // 颜色预览
              Container(
                width: 200,
                height: 60,
                decoration: BoxDecoration(
                  color: tempColor,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _currentColor = tempColor;
              });
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 构建颜色滑块
  Widget _buildColorSlider(
    String label,
    double value,
    Color color,
    Function(double) onChanged,
  ) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Row(
          children: [
            SizedBox(
              width: 20,
              child: Text(label),
            ),
            Expanded(
              child: Slider(
                value: value,
                min: 0,
                max: 255,
                activeColor: color,
                onChanged: (newValue) {
                  setState(() {
                    onChanged(newValue);
                  });
                },
              ),
            ),
            SizedBox(
              width: 40,
              child: Text('${value.round()}'),
            ),
          ],
        );
      },
    );
  }

  /// 显示背景颜色选择器对话框
  void _showBackgroundColorPicker(BitmapModel model) {
    Color tempColor = _backgroundColor;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择背景色'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // RGB 滑块
              _buildColorSlider(
                'R',
                tempColor.red.toDouble(),
                Colors.red,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    value.round(),
                    tempColor.green,
                    tempColor.blue,
                  );
                },
              ),
              _buildColorSlider(
                'G',
                tempColor.green.toDouble(),
                Colors.green,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    tempColor.red,
                    value.round(),
                    tempColor.blue,
                  );
                },
              ),
              _buildColorSlider(
                'B',
                tempColor.blue.toDouble(),
                Colors.blue,
                (value) {
                  tempColor = Color.fromARGB(
                    tempColor.alpha,
                    tempColor.red,
                    tempColor.green,
                    value.round(),
                  );
                },
              ),
              const SizedBox(height: 16),
              // 颜色预览
              Container(
                width: 200,
                height: 60,
                decoration: BoxDecoration(
                  color: tempColor,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _backgroundColor = tempColor;
              });
              Navigator.of(context).pop();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 构建状态栏
  Widget _buildStatusBar(BitmapModel model) {
    final stats = model.getStatistics();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        border: Border(top: BorderSide(color: Colors.grey[400]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text('当前工具: ${DrawingToolHelper.getToolName(_currentTool)}'),
          if (_currentTool == DrawingTool.pen ||
              _currentTool == DrawingTool.eraser)
            Text('画笔大小: $_brushSize'),
          if (model.pixelFormat != PixelFormat.monochrome) ...[
            Text(
                '前景: RGB(${_currentColor.red},${_currentColor.green},${_currentColor.blue})'),
            Text(
                '背景: RGB(${_backgroundColor.red},${_backgroundColor.green},${_backgroundColor.blue})'),
          ],
          Text('格式: ${stats['pixelFormat']}'),
          Text('尺寸: ${stats['width']}×${stats['height']}'),
          if (model.pixelFormat == PixelFormat.monochrome) ...[
            Text('黑点: ${stats['blackPixels']}'),
            Text('填充率: ${stats['fillRate']}%'),
          ] else ...[
            Text('字节: ${stats['totalBytes']}'),
          ],
        ],
      ),
    );
  }

  /// 处理绘制开始
  void _handlePanStart(DragStartDetails details, BitmapModel model) {
    final RenderBox? box =
        _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final localPosition = box.globalToLocal(details.globalPosition);

    // 计算点击的像素位置
    final col = (localPosition.dx / 8.0).floor();
    final row = (localPosition.dy / 8.0).floor();

    if (col >= 0 && col < model.width && row >= 0 && row < model.height) {
      setState(() {
        _isDrawing = true;
        _startX = col;
        _startY = row;
        _previewPoints = [];
      });

      // 对于即时工具（画笔、橡皮擦、填充），立即执行
      if (_currentTool == DrawingTool.pen ||
          _currentTool == DrawingTool.eraser) {
        _drawBrush(model, col, row);
      } else if (_currentTool == DrawingTool.fill) {
        final isColorMode = model.pixelFormat != PixelFormat.monochrome;
        final points = DrawingToolHelper.floodFill(
          model.pixels,
          col,
          row,
          _drawValue,
        );
        for (var point in points) {
          if (isColorMode) {
            // RGB 模式：设置颜色
            final colorValue = _currentColor.value;
            model.setColorPixel(point.y, point.x, colorValue.toSigned(32));
          } else {
            // 单色模式：设置黑白
            model.setPixel(point.y, point.x, _drawValue);
          }
        }
        setState(() {
          _isDrawing = false;
        });
      }
    }
  }

  /// 处理绘制更新
  void _handlePanUpdate(DragUpdateDetails details, BitmapModel model) {
    if (!_isDrawing) return;

    final RenderBox? box =
        _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final localPosition = box.globalToLocal(details.globalPosition);

    final col = (localPosition.dx / 8.0).floor();
    final row = (localPosition.dy / 8.0).floor();

    if (col >= 0 && col < model.width && row >= 0 && row < model.height) {
      if (_currentTool == DrawingTool.pen ||
          _currentTool == DrawingTool.eraser) {
        // 画笔和橡皮擦：直接绘制
        _drawBrush(model, col, row);
      } else if (_startX != null && _startY != null) {
        // 形状工具：更新预览
        setState(() {
          _previewPoints = _calculateShapePoints(_startX!, _startY!, col, row);
        });
      }
    }
  }

  /// 处理绘制结束
  void _handlePanEnd(BitmapModel model) {
    if (!_isDrawing) return;

    // 对于形状工具，应用预览的点
    if (_previewPoints.isNotEmpty) {
      final isColorMode = model.pixelFormat != PixelFormat.monochrome;

      for (var point in _previewPoints) {
        if (point.y >= 0 &&
            point.y < model.height &&
            point.x >= 0 &&
            point.x < model.width) {
          if (isColorMode && _currentTool != DrawingTool.eraser) {
            // RGB 模式：设置颜色
            final colorValue = _currentColor.value;
            model.setColorPixel(point.y, point.x, colorValue.toSigned(32));
          } else {
            // 单色模式：设置黑白
            model.setPixel(point.y, point.x, _drawValue);
          }
        }
      }
    }

    setState(() {
      _isDrawing = false;
      _startX = null;
      _startY = null;
      _previewPoints = [];
    });
  }

  /// 绘制画笔（支持不同大小）
  void _drawBrush(BitmapModel model, int centerX, int centerY) {
    // 在 RGB 模式下使用颜色，在单色模式下使用黑白
    final isColorMode = model.pixelFormat != PixelFormat.monochrome;

    if (_brushSize == 1) {
      // 单像素
      if (isColorMode && _currentTool == DrawingTool.pen) {
        // RGB 模式：设置颜色
        final colorValue = _currentColor.value;
        model.setColorPixel(centerY, centerX, colorValue.toSigned(32));
      } else {
        // 单色模式：设置黑白
        model.setPixel(centerY, centerX, _drawValue);
      }
    } else {
      // 多像素画笔（圆形）
      final radius = (_brushSize - 1) / 2;
      for (int dy = -_brushSize ~/ 2; dy <= _brushSize ~/ 2; dy++) {
        for (int dx = -_brushSize ~/ 2; dx <= _brushSize ~/ 2; dx++) {
          // 圆形画笔
          if (dx * dx + dy * dy <= radius * radius + radius) {
            final x = centerX + dx;
            final y = centerY + dy;
            if (y >= 0 && y < model.height && x >= 0 && x < model.width) {
              if (isColorMode && _currentTool == DrawingTool.pen) {
                final colorValue = _currentColor.value;
                model.setColorPixel(y, x, colorValue.toSigned(32));
              } else {
                model.setPixel(y, x, _drawValue);
              }
            }
          }
        }
      }
    }
  }

  /// 计算形状的点
  List<Point> _calculateShapePoints(int x0, int y0, int x1, int y1) {
    switch (_currentTool) {
      case DrawingTool.line:
        return DrawingToolHelper.drawLine(x0, y0, x1, y1);

      case DrawingTool.rectangle:
        return DrawingToolHelper.drawRectangle(x0, y0, x1, y1);

      case DrawingTool.filledRectangle:
        return DrawingToolHelper.drawFilledRectangle(x0, y0, x1, y1);

      case DrawingTool.circle:
        final radius = DrawingToolHelper.calculateRadius(x0, y0, x1, y1);
        return DrawingToolHelper.drawCircle(x0, y0, radius);

      case DrawingTool.filledCircle:
        final radius = DrawingToolHelper.calculateRadius(x0, y0, x1, y1);
        return DrawingToolHelper.drawFilledCircle(x0, y0, radius);

      default:
        return [];
    }
  }
}

/// 点阵绘制器
class BitmapPainter extends CustomPainter {
  final List<List<bool>> pixels;
  final List<List<int>> colorPixels;
  final PixelFormat pixelFormat;
  final Color backgroundColor;
  final int width;
  final int height;
  final List<Point> previewPoints;
  final bool previewValue;

  BitmapPainter({
    required this.pixels,
    required this.colorPixels,
    required this.pixelFormat,
    this.backgroundColor = Colors.white,
    required this.width,
    required this.height,
    this.previewPoints = const [],
    this.previewValue = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pixelSize = 8.0;

    // 绘制背景（仅在 RGB 模式下）
    if (pixelFormat != PixelFormat.monochrome) {
      final backgroundPaint = Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(0, 0, width * pixelSize, height * pixelSize),
        backgroundPaint,
      );
    }

    // 绘制网格
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= width; i++) {
      canvas.drawLine(
        Offset(i * pixelSize, 0),
        Offset(i * pixelSize, height * pixelSize),
        gridPaint,
      );
    }

    for (int i = 0; i <= height; i++) {
      canvas.drawLine(
        Offset(0, i * pixelSize),
        Offset(width * pixelSize, i * pixelSize),
        gridPaint,
      );
    }

    // 绘制像素
    final pixelPaint = Paint()..style = PaintingStyle.fill;

    for (int row = 0; row < height; row++) {
      for (int col = 0; col < width; col++) {
        Color pixelColor;

        if (pixelFormat == PixelFormat.monochrome) {
          // 单色模式：黑白
          if (!pixels[row][col]) continue; // 白色像素不绘制
          pixelColor = Colors.black;
        } else {
          // 彩色模式：从 colorPixels 获取颜色
          final argb = colorPixels[row][col];
          final a = (argb >> 24) & 0xFF;
          final r = (argb >> 16) & 0xFF;
          final g = (argb >> 8) & 0xFF;
          final b = argb & 0xFF;
          pixelColor = Color.fromARGB(a, r, g, b);

          // 如果颜色与背景色相同，跳过（优化性能）
          if (r == backgroundColor.red &&
              g == backgroundColor.green &&
              b == backgroundColor.blue) continue;
        }

        pixelPaint.color = pixelColor;
        canvas.drawRect(
          Rect.fromLTWH(
            col * pixelSize + 1,
            row * pixelSize + 1,
            pixelSize - 2,
            pixelSize - 2,
          ),
          pixelPaint,
        );
      }
    }

    // 绘制预览点
    if (previewPoints.isNotEmpty) {
      final previewPaint = Paint()
        ..color = previewValue
            ? Colors.blue.withOpacity(0.5)
            : Colors.red.withOpacity(0.5)
        ..style = PaintingStyle.fill;

      for (var point in previewPoints) {
        if (point.y >= 0 &&
            point.y < height &&
            point.x >= 0 &&
            point.x < width) {
          canvas.drawRect(
            Rect.fromLTWH(
              point.x * pixelSize + 1,
              point.y * pixelSize + 1,
              pixelSize - 2,
              pixelSize - 2,
            ),
            previewPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant BitmapPainter oldDelegate) {
    return oldDelegate.pixels != pixels ||
        oldDelegate.previewPoints != previewPoints;
  }
}
