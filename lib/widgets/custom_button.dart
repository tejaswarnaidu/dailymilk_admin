import 'package:flutter/material.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.boxShadow,
    this.gradient,
  }) : super(key: key);

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled && !widget.isLoading && mounted) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _handleTapEnd();
  }

  void _handleTapCancel() {
    _handleTapEnd();
  }

  void _handleTapEnd() {
    if (_isPressed && mounted) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTap() {
    if (widget.enabled && !widget.isLoading && widget.onPressed != null) {
      try {
        widget.onPressed!();
      } catch (e) {
        print('❌ Error in button onPressed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = _getButtonStyle(theme);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: widget.enabled && !widget.isLoading
                ? _handleTap
                : null,
            child: Container(
              width: widget.width ?? _getDefaultWidth(),
              height: widget.height ?? _getDefaultHeight(),
              padding: widget.padding ?? _getDefaultPadding(),
              decoration: _getDecoration(buttonStyle),
              child: _buildButtonContent(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtonContent() {
    if (widget.isLoading) {
      return _buildLoadingContent();
    }

    if (widget.icon != null) {
      return _buildIconTextContent();
    }

    return _buildTextContent();
  }

  Widget _buildLoadingContent() {
    final buttonStyle = _getButtonStyle(Theme.of(context));
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: _getIconSize() * 0.8,
          height: _getIconSize() * 0.8,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(buttonStyle.textColor),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Loading...',
          style: TextStyle(
            color: buttonStyle.textColor,
            fontSize: _getFontSize(),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildIconTextContent() {
    final buttonStyle = _getButtonStyle(Theme.of(context));
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(widget.icon, size: _getIconSize(), color: buttonStyle.textColor),
        const SizedBox(width: 8),
        Text(
          widget.text,
          style: TextStyle(
            color: buttonStyle.textColor,
            fontSize: _getFontSize(),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTextContent() {
    final buttonStyle = _getButtonStyle(Theme.of(context));
    return Center(
      child: Text(
        widget.text,
        style: TextStyle(
          color: buttonStyle.textColor,
          fontSize: _getFontSize(),
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  BoxDecoration _getDecoration(ButtonStyle buttonStyle) {
    return BoxDecoration(
      color: widget.gradient == null ? buttonStyle.backgroundColor : null,
      gradient: widget.gradient,
      border: buttonStyle.borderColor != null
          ? Border.all(color: buttonStyle.borderColor!, width: 1.5)
          : null,
      borderRadius: widget.borderRadius ?? _getDefaultBorderRadius(),
      boxShadow: widget.enabled && !widget.isLoading
          ? (widget.boxShadow ?? _getDefaultBoxShadow(buttonStyle))
          : null,
    );
  }

  ButtonStyle _getButtonStyle(ThemeData theme) {
    if (!widget.enabled || widget.isLoading) {
      return ButtonStyle(
        backgroundColor: Colors.grey[300]!,
        textColor: Colors.grey[600]!,
        borderColor: Colors.grey[400],
      );
    }

    switch (widget.type) {
      case ButtonType.primary:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFF4ECDC4),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.secondary:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? Colors.white,
          textColor: widget.textColor ?? const Color(0xFF4ECDC4),
          borderColor: widget.borderColor ?? const Color(0xFF4ECDC4),
        );
      case ButtonType.success:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFF4CAF50),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.danger:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFFf44336),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.warning:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFFFF9800),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.info:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFF2196F3),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.light:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFFF8F9FA),
          textColor: widget.textColor ?? const Color(0xFF495057),
          borderColor: widget.borderColor ?? const Color(0xFFDEE2E6),
        );
      case ButtonType.dark:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? const Color(0xFF343A40),
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
      case ButtonType.outline:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? Colors.transparent,
          textColor: widget.textColor ?? const Color(0xFF4ECDC4),
          borderColor: widget.borderColor ?? const Color(0xFF4ECDC4),
        );
      case ButtonType.text:
        return ButtonStyle(
          backgroundColor: widget.backgroundColor ?? Colors.transparent,
          textColor: widget.textColor ?? const Color(0xFF4ECDC4),
          borderColor: widget.borderColor,
        );
      case ButtonType.gradient:
        return ButtonStyle(
          backgroundColor: Colors.transparent,
          textColor: widget.textColor ?? Colors.white,
          borderColor: widget.borderColor,
        );
    }
  }

  double? _getDefaultWidth() {
    switch (widget.size) {
      case ButtonSize.small:
        return null;
      case ButtonSize.medium:
        return null;
      case ButtonSize.large:
        return null;
      case ButtonSize.extraLarge:
        return double.infinity;
    }
  }

  double _getDefaultHeight() {
    switch (widget.size) {
      case ButtonSize.small:
        return 32;
      case ButtonSize.medium:
        return 40;
      case ButtonSize.large:
        return 48;
      case ButtonSize.extraLarge:
        return 56;
    }
  }

  EdgeInsetsGeometry _getDefaultPadding() {
    switch (widget.size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case ButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
      case ButtonSize.extraLarge:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    }
  }

  double _getFontSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 12;
      case ButtonSize.medium:
        return 14;
      case ButtonSize.large:
        return 16;
      case ButtonSize.extraLarge:
        return 18;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 14;
      case ButtonSize.medium:
        return 16;
      case ButtonSize.large:
        return 18;
      case ButtonSize.extraLarge:
        return 20;
    }
  }

  BorderRadius _getDefaultBorderRadius() {
    switch (widget.size) {
      case ButtonSize.small:
        return BorderRadius.circular(6);
      case ButtonSize.medium:
        return BorderRadius.circular(8);
      case ButtonSize.large:
        return BorderRadius.circular(10);
      case ButtonSize.extraLarge:
        return BorderRadius.circular(12);
    }
  }

  List<BoxShadow> _getDefaultBoxShadow(ButtonStyle buttonStyle) {
    if (widget.type == ButtonType.text || widget.type == ButtonType.outline) {
      return [];
    }

    return [
      BoxShadow(
        color: buttonStyle.backgroundColor.withOpacity(0.3),
        spreadRadius: 0,
        blurRadius: 8,
        offset: const Offset(0, 3),
      ),
    ];
  }
}

// Enum definitions
enum ButtonType {
  primary,
  secondary,
  success,
  danger,
  warning,
  info,
  light,
  dark,
  outline,
  text,
  gradient,
}

enum ButtonSize { small, medium, large, extraLarge }

// Button style class
class ButtonStyle {
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  ButtonStyle({
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
  });
}

// Predefined gradient button widgets
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;
  final ButtonSize size;
  final double? width;
  final double? height;

  const GradientButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    this.size = ButtonSize.medium,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      enabled: enabled,
      size: size,
      width: width,
      height: height,
      type: ButtonType.gradient,
      gradient: const LinearGradient(
        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}

// Action button for tables
class ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final String? tooltip;
  final double size;

  const ActionButton({
    Key? key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.tooltip,
    this.size = 32,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? const Color(0xFF4ECDC4),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: (backgroundColor ?? const Color(0xFF4ECDC4)).withOpacity(
                0.3,
              ),
              spreadRadius: 0,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: size * 0.5, color: iconColor ?? Colors.white),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}

// Quick action buttons for common actions
class EditButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const EditButton({Key? key, this.onPressed, this.size = 32})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionButton(
      icon: Icons.edit,
      onPressed: onPressed,
      backgroundColor: Colors.cyan[600],
      tooltip: 'Edit',
      size: size,
    );
  }
}

class DeleteButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const DeleteButton({Key? key, this.onPressed, this.size = 32})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionButton(
      icon: Icons.delete,
      onPressed: onPressed,
      backgroundColor: Colors.red[600],
      tooltip: 'Delete',
      size: size,
    );
  }
}

class ViewButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const ViewButton({Key? key, this.onPressed, this.size = 32})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionButton(
      icon: Icons.visibility,
      onPressed: onPressed,
      backgroundColor: Colors.blue[600],
      tooltip: 'View',
      size: size,
    );
  }
}

class AddButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final ButtonSize size;

  const AddButton({
    Key? key,
    this.text = 'Add',
    this.onPressed,
    this.isLoading = false,
    this.size = ButtonSize.medium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      text: text,
      onPressed: onPressed,
      icon: Icons.add_rounded,
      isLoading: isLoading,
      size: size,
    );
  }
}

class SaveButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final ButtonSize size;

  const SaveButton({
    Key? key,
    this.onPressed,
    this.isLoading = false,
    this.size = ButtonSize.medium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: 'Save',
      onPressed: onPressed,
      icon: Icons.save,
      isLoading: isLoading,
      size: size,
      type: ButtonType.success,
    );
  }
}

class CancelButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonSize size;

  const CancelButton({Key? key, this.onPressed, this.size = ButtonSize.medium})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: 'Cancel',
      onPressed: onPressed,
      icon: Icons.close,
      size: size,
      type: ButtonType.outline,
    );
  }
}
